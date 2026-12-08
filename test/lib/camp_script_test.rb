require "test_helper"
require "open3"

# ./camp run from inside the camp: every message tells the owner what to do next.
class CampScriptTest < ActiveSupport::TestCase
  CAMP = Rails.root.join("camp").to_s

  setup { skip "runs only inside the camp" unless File.exist?("/.dockerenv") }

  def camp(*args)
    out, status = Open3.capture2e(CAMP, *args, stdin_data: "")
    [ out, status ]
  end

  test "plain ./camp says you're inside and how to leave" do
    out, status = camp
    assert status.success?
    assert_includes out, "already in the camp"
    assert_includes out, "./camp leave"
  end

  test "./camp exit leaves like ./camp leave, never says it runs on your computer" do
    out, = camp("exit")
    assert_not_includes out, "runs on your computer"
    assert_equal camp("leave").first, out
  end

  test "an unknown command lists the real ones" do
    out, status = camp("bogus")
    assert_not status.success?
    assert_includes out, "isn't a camp command"
    assert_includes out, "./camp status"
    assert_not_includes out, "runs on your computer"
  end

  test "reset and down still say they run on your computer" do
    %w[reset down shots].each do |cmd|
      out, = camp(cmd)
      assert_includes out, "runs on your computer", cmd
    end
  end
end
