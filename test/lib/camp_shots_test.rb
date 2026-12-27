require "test_helper"
require "open3"
require "tmpdir"

# bin/camp-shots: which folder on the owner's computer Claude may read screenshots from.
# Runs on the owner's computer (from ./camp), which copies the newest screenshots into shots/
# (cloud folders like Dropbox can't be mounted into Docker). Tested here against temporary folders.
class CampShotsTest < ActiveSupport::TestCase
  SCRIPT = Rails.root.join("bin/camp-shots").to_s

  setup do
    @root = Dir.mktmpdir
    @project = File.join(@root, "project")
    @home = File.join(@root, "home")
    @src = File.join(@home, "Dropbox", "Screenshots")
    FileUtils.mkdir_p([ @project, @src ])
    @env = File.join(@project, ".env")
    File.write(@env, "OWNER_NAME=Pat Example\nAPP_PORT=3000\n")
    @dest = File.join(@project, "shots", "copied")
    @pidfile = File.join(@project, "tmp", "shots.pid")
    fake_defaults
  end

  # macOS's `defaults` ignores HOME and changes the real computer's settings. This stand-in comes first
  # on the PATH: it writes down how it was called, and has no screenshot folder set.
  def fake_defaults
    bin = File.join(@root, "bin")
    @defaults_log = File.join(@root, "defaults.log")
    FileUtils.mkdir_p(bin)
    File.write(File.join(bin, "defaults"), %(#!/bin/sh\necho "$@" >> "#{@defaults_log}"\n[ "$1" != read ]\n))
    FileUtils.chmod(0o755, File.join(bin, "defaults"))
    @script_env = { "HOME" => @home, "PATH" => "#{bin}:#{ENV["PATH"]}" }
  end

  teardown do
    shots("stop", @pidfile)
    FileUtils.remove_entry(@root)
  end

  def shots(*args, stdin: "")
    out, err, status = Open3.capture3(@script_env, SCRIPT, *args, stdin_data: stdin)
    [ out, err, status ]
  end

  def screenshot(name, age_seconds)
    path = File.join(@src, name)
    File.write(path, "png")
    File.utime(Time.now - age_seconds, Time.now - age_seconds, path)
  end

  def copied = Dir.children(@dest).sort

  def saved = File.read(@env)[/^CAMP_SHOTS_DIR=(.*)$/, 1]

  test "set saves a folder with spaces, quoted, and keeps every other line" do
    folder = File.join(@home, "Pat Example", "Screenshots")
    FileUtils.mkdir_p(folder)
    _, err, status = shots("set", @env, folder)
    assert status.success?, err
    assert_equal %("#{folder}"), saved
    assert_includes File.read(@env), "OWNER_NAME=Pat Example\nAPP_PORT=3000\n"
  end

  test "set replaces an earlier choice instead of adding a second line" do
    shots("set", @env, "none")
    shots("set", @env, @home)
    assert_equal 1, File.read(@env).scan(/^CAMP_SHOTS_DIR=/).size
    assert_equal %("#{@home}"), saved
  end

  test "set expands ~ to the home folder" do
    shots("set", @env, "~")
    assert_equal %("#{@home}"), saved
  end

  test "set refuses a folder that doesn't exist, and saves nothing" do
    _, err, status = shots("set", @env, File.join(@home, "nope"))
    assert_not status.success?
    assert_includes err, "doesn't exist"
    assert_nil saved
  end

  test "set none records the choice so ./camp doesn't ask again" do
    _, _, status = shots("set", @env, "none")
    assert status.success?
    assert_equal "none", saved
    assert shots("asked", @env).last.success?
  end

  test "asked is false before any choice" do
    assert_not shots("asked", @env).last.success?
  end

  test "ask: choosing a typed path (e.g. Dropbox) saves it" do
    folder = File.join(@home, "Dropbox", "Screenshots")
    FileUtils.mkdir_p(folder)
    out, err, status = shots("ask", @env, stdin: "3\n#{folder}\n")
    assert status.success?, out + err
    assert_includes out, "never committed"
    assert_equal %("#{folder}"), saved
  end

  test "ask: a typed path with escaped spaces, quotes or a trailing space (as dragging a folder into Terminal gives) works" do
    folder = File.join(@home, "Pat Example", "Screenshots")
    FileUtils.mkdir_p(folder)
    [ "~/Pat\\ Example/Screenshots", "'#{folder}' ", %("~/Pat Example/Screenshots/") ].each do |typed|
      File.write(@env, "")
      _, err, status = shots("ask", @env, stdin: "3\n#{typed}\n")
      assert status.success?, err
      assert_equal %("#{folder}"), saved, typed
    end
  end

  test "ask: the recommended choice creates ~/Screenshots, points the Mac at it and saves it" do
    _, err, status = shots("ask", @env, stdin: "2\n")
    assert status.success?, err
    assert Dir.exist?(File.join(@home, "Screenshots"))
    assert_equal %("#{@home}/Screenshots"), saved
    assert_includes File.read(@defaults_log), "write com.apple.screencapture location #{@home}/Screenshots"
  end

  test "ask: none saves none" do
    shots("ask", @env, stdin: "4\n")
    assert_equal "none", saved
  end

  test "ask: no answer (no keyboard) changes nothing" do
    _, _, status = shots("ask", @env, stdin: "")
    assert status.success?
    assert_nil saved
  end

  test "sync copies the newest screenshots, names with spaces intact, and nothing else" do
    screenshot("Screenshot 2026-12-08 at 4.28.11 PM.png", 10)
    screenshot("older.jpg", 100)
    File.write(File.join(@src, "notes.txt"), "private")
    shots("set", @env, @src)
    _, err, status = shots("sync", @env, @dest)
    assert status.success?, err
    assert_equal [ "Screenshot 2026-12-08 at 4.28.11 PM.png", "older.jpg" ], copied
  end

  test "sync succeeds on a folder with thousands of screenshots (a long listing is cut short)" do
    3000.times { |i| File.write(File.join(@src, "Screenshot 2026-12-08 at 4.28.#{format('%04d', i)} PM with a long name.png"), "") }
    shots("set", @env, @src)
    _, err, status = shots("sync", @env, @dest)
    assert status.success?, "exit #{status.exitstatus} #{err}"
    assert_equal 10, copied.size
  end

  test "sync succeeds on a folder with no screenshots" do
    File.write(File.join(@src, "notes.txt"), "")
    shots("set", @env, @src)
    _, err, status = shots("sync", @env, @dest)
    assert status.success?, "exit #{status.exitstatus} #{err}"
  end

  test "sync keeps only the newest 10" do
    12.times { |i| screenshot("shot #{format('%02d', i)}.png", i * 10) }
    shots("set", @env, @src)
    shots("sync", @env, @dest)
    assert_equal 10, copied.size
    assert_not_includes copied, "shot 11.png"
    assert_not_includes copied, "shot 10.png"
  end

  test "sync with none, or no choice, leaves shots/ alone" do
    mine = File.join(@project, "shots", "mine.png")
    FileUtils.mkdir_p(File.dirname(mine))
    File.write(mine, "png")
    shots("sync", @env, @dest)
    shots("set", @env, "none")
    _, _, status = shots("sync", @env, @dest)
    assert status.success?
    assert File.exist?(mine)
  end

  test "sync warns plainly when the chosen folder has gone missing" do
    shots("set", @env, @src)
    FileUtils.remove_entry(@src)
    _, err, status = shots("sync", @env, @dest)
    assert status.success?
    assert_includes err, "./camp shots"
  end

  test "watch copies new screenshots in the background until stopped, and never runs twice" do
    shots("set", @env, @src)
    pidfile = @pidfile
    env = @script_env.merge("CAMP_SHOTS_INTERVAL" => "0.2")
    Open3.capture3(env, SCRIPT, "watch", @env, @dest, pidfile)
    assert(20.times.any? { sleep 0.1; File.exist?(pidfile) })
    pid = File.read(pidfile).to_i
    Open3.capture3(env, SCRIPT, "watch", @env, @dest, pidfile)
    assert_equal pid, File.read(pidfile).to_i

    screenshot("fresh.png", 0)
    assert(10.times.any? { sleep 0.2; File.exist?(File.join(@dest, "fresh.png")) })

    shots("stop", pidfile)
    assert_not File.exist?(pidfile)
    sleep 0.5
    screenshot("after stop.png", 0)
    sleep 0.6
    assert_not File.exist?(File.join(@dest, "after stop.png"))
  end

  test "the owner's own files in shots/ are never touched by the copier" do
    mine = File.join(@project, "shots", "mine.png")
    FileUtils.mkdir_p(File.dirname(mine))
    File.write(mine, "png")
    12.times { |i| screenshot("shot #{i}.png", i) }
    shots("set", @env, @src)
    shots("sync", @env, @dest)
    assert File.exist?(mine)
  end

  test "changing the folder, or choosing none, removes the old folder's copies" do
    screenshot("old.png", 5)
    shots("set", @env, @src)
    shots("sync", @env, @dest)
    assert_equal [ "old.png" ], copied
    shots("set", @env, "none")
    assert_empty Dir.exist?(@dest) ? copied : []
  end

  test "set refuses a folder inside the project (the copies would copy themselves)" do
    FileUtils.mkdir_p(@dest)
    _, err, status = shots("set", @env, File.join(@project, "shots"))
    assert_not status.success?
    assert_includes err, "project"
    assert_nil saved
  end

  test "set refuses a path with $, \" or ` in it" do
    odd = File.join(@home, "a$b")
    FileUtils.mkdir_p(odd)
    _, _, status = shots("set", @env, odd)
    assert_not status.success?
    assert_nil saved
  end

  test "a saved folder is read correctly from a .env with Windows line endings" do
    screenshot("crlf.png", 1)
    File.write(@env, %(APP_PORT=3000\r\nCAMP_SHOTS_DIR="#{@src}"\r\n))
    _, err, status = shots("sync", @env, @dest)
    assert status.success?
    assert_empty err
    assert_equal [ "crlf.png" ], copied
  end

  test "a screenshot saved again under the same name is copied again" do
    screenshot("same.png", 60)
    shots("set", @env, @src)
    shots("sync", @env, @dest)
    File.write(File.join(@src, "same.png"), "newer")
    shots("sync", @env, @dest)
    assert_equal "newer", File.read(File.join(@dest, "same.png"))
  end

  test "ask: an unknown choice saves none, so the question isn't repeated on every start" do
    _, _, status = shots("ask", @env, stdin: "9\n")
    assert status.success?
    assert_equal "none", saved
  end

  test "ask: choosing a detected folder that doesn't exist doesn't fail" do
    _, _, status = shots("ask", @env, stdin: "1\n")
    assert status.success?
  end

  test "a stale pidfile naming some other process is ignored, and that process is never stopped" do
    other = Process.spawn("sleep 30")
    FileUtils.mkdir_p(File.dirname(@pidfile))
    File.write(@pidfile, other.to_s)
    shots("set", @env, @src)
    Open3.capture3(@script_env.merge("CAMP_SHOTS_INTERVAL" => "0.2"), SCRIPT, "watch", @env, @dest, @pidfile)
    sleep 0.3
    assert_not_equal other, File.read(@pidfile).to_i
    shots("stop", @pidfile)
    assert Process.kill(0, other)
  ensure
    Process.kill("KILL", other)
    Process.wait(other)
  end
end
