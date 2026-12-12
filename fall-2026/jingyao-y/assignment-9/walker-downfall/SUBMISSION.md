# Downfall · Assignment 9

- Repository: https://github.com/nikbearbrown/csye-7270-building-virtual-environments
- Branch Jingyao_Y · fall-2026/jingyao-y/assignment-9/walker-downfall
- Local tag a9. The companion Canvas note records the resolved submission SHA. Remote publication and Canvas submission unverified.
- Game-source revision shown: e8b8ecce28090fc2992d195618997cbbc8e0d42e
- Windows · Godot 4.7.2 · Forward+ · D3D12
- Enemy FSM in entities/enemy.gd and entities/guard_post.gd. Approach and retreat on the mine floor, then compare the city group. Use F3 to toggle the decision overlay. Open project.godot after import. See README.md for run commands.
- Learner: a beginning Godot developer comfortable with GDScript and movement, new to perception, navigation and state transitions.
- Exercises: ex1_activation, ex2_path, ex3_aggro and ex4_return. Four assertion-based failures on starter and 34 passing assertions on solution. Run `bash scripts/check-teach.sh` with GODOT set.
- Performance: 60 enemies averaged 2.9941 ms per tick (49.90 microseconds each). 80 enemies averaged 3.7117 ms per tick (46.40 microseconds each). The three-run mean was over the 2.0 ms target.  AMD Ryzen 9 7940HX. See TEST-REPORT.md.
- Tryout: none, effectiveness labelled predicted.
- Film: claude-liam-downfall-walkthrough.mp4. Local master only. Course storage URL pending.
- SHA-256: `32d3e855f0d9d693df8d3b1ba55fc51cd4d06637db8679020b675e7b6d7c19ab`.
- Contributions: student selection and project context, agent-supported development, testing, documentation and scripted-input capture. See SOURCES.md and FRICTIONAL.md.
- Limits: 12 suite failures or timeouts in the main sweep. Guard repeat instability, no human walkthrough or personal play sign-off. The working handout reuses the existing brief and needs original student explanation. The installed jingle pool differs from the legacy skill path.
