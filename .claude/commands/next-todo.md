Read `scope.md` and find all unchecked `- [ ]` user stories. This is the authoritative todo list.

**Respect the build layers.** Every feature area is tagged `[L1]`/`[L2]`/`[L3]` (see scope.md's `## Build Layers`). Priority tags (`[P0]`/`[P1]`/`[P2]`) rank stories *within* a layer.

1. **Filter to the current layer.** Work the lowest incomplete layer first: finish L1 before L2, L2 before L3. Do not pull later-layer work forward.

2. **Group and sequence** the unchecked items in that layer: cluster items that touch the same model, feature area or user flow. Higher priority first. Unrelated items stay separate.

3. **Pick the best first batch**: the tightest cluster of related items (or a single item). Say briefly why you grouped them, and name the layer + priority.

4. **Read the relevant code**: the models, controllers, views, services and tests the batch touches. Do this before asking anything.

5. **Brief the human**, short:
   - The batch you propose (with layer + priority tags)
   - Current state in the code, anything surprising
   - Clarifying questions before starting

6. **Stop and wait.** Do not begin implementation until the human confirms or adjusts scope.
