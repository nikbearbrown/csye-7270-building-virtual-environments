# SHOTLIST — A Behaviour Tree for the Great Wolf

What is on screen in each beat. CAPTURE beats are real Movie Maker captures with scripted input; their segments (and the on-screen label of each) come from capture-src/media-plan.json. GRAPHIC beats are Remotion compositions from the toolkit, rendered by remotion_scenes.py.

| Beat | Start | Length | Type | What is on screen |
|---|---|---|---|---|
| B00 | 0:00.00 | 16.17 s | GRAPHIC · ClaudeComposerAsk | composer card on cream; greeting 'Merhaba, Liam'; the reconstructed Walker ask types; three result lines from the logs |
| B01 | 0:16.17 | 22.70 s | GRAPHIC · BrutalistHesitantWriter | 'The great wolf's brain is a switch.' types; 'switch' struck, 'tree' typed; the slice and its limits settle |
| B02 | 0:38.87 | 22.70 s | GRAPHIC · GodotDevWorkbench | the tree on the left, notes on the right; Selector line highlighted; branches highlighted top to bottom |
| B03 | 1:01.57 | 19.57 s | GRAPHIC · WalkerGodotSetup | SUCCESS; FAILURE; RUNNING, highlighted |
| B04 | 1:21.13 | 18.27 s | GRAPHIC · SkillTeardownMechanism | eyebrow and heading; the three reasons; label: a reading |
| B05 | 1:39.40 | 20.73 s | GRAPHIC · WalkerGodotSetup | the learner; the four objectives |
| B06 | 2:00.13 | 28.40 s | GRAPHIC · WalkerGodotSetup | isolated copy; input driver; Movie Maker; tick log |
| B07 | 2:28.53 | 19.57 s | CAPTURE | 0.00-19.57 s: HELD FRAME walk-in f60 |
| B08 | 2:48.10 | 9.23 s | CAPTURE | 0.00-5.03 s: SCRIPTED INPUT real time walk-in f0-300; 5.03-9.23 s: HELD FRAME walk-in f300 |
| B09 | 2:57.33 | 15.23 s | CAPTURE | 0.00-13.87 s: LABELLED REPLAY 1/8 walk-in f96-199; 13.87-15.23 s: HELD FRAME walk-in f200 |
| B10 | 3:12.57 | 13.77 s | CAPTURE | 0.00-3.03 s: SCRIPTED INPUT real time red-gold-jump f0-180; 3.03-9.07 s: LABELLED REPLAY 1/2 red-gold-jump f0-180; 9.07-13.77 s: HELD FRAME red-gold-jump f180 |
| B11 | 3:26.33 | 13.80 s | CAPTURE | 0.00-8.80 s: LABELLED REPLAY 1/8 red-gold-jump f0-65; 8.80-13.80 s: HELD FRAME red-gold-jump f30 |
| B12 | 3:40.13 | 17.30 s | CAPTURE | 0.00-7.00 s: HELD FRAME red-gold-jump f64; 7.00-16.00 s: LABELLED REPLAY 1/6 red-gold-jump f60-149; 16.00-17.30 s: HELD FRAME red-gold-jump f150 |
| B13 | 3:57.43 | 14.37 s | CAPTURE | 0.00-8.00 s: HELD FRAME far-hit-chase f5; 8.00-13.37 s: SCRIPTED INPUT real time far-hit-chase f0-320; 13.37-14.37 s: HELD FRAME far-hit-chase f320 |
| B14 | 4:11.80 | 13.90 s | CAPTURE | 0.00-11.00 s: LABELLED REPLAY 1/6 far-hit-chase f70-179; 11.00-13.90 s: HELD FRAME far-hit-chase f175 |
| B15 | 4:25.70 | 14.73 s | CAPTURE | 0.00-3.00 s: HELD FRAME far-hit-chase f205; 3.00-4.93 s: SCRIPTED INPUT real time far-hit-chase f205-320; 4.93-7.93 s: LABELLED REPLAY 1/4 far-hit-chase f205-249; 7.93-14.73 s: HELD FRAME far-hit-chase f300 |
| B16 | 4:40.43 | 19.50 s | CAPTURE | 0.00-2.53 s: SCRIPTED INPUT real time sight-chase-lunge-hit f0-150; 2.53-5.20 s: LABELLED REPLAY 1/2 sight-chase-lunge-hit f0-79; 5.20-10.70 s: HELD FRAME sight-chase-lunge-hit f60; 10.70-12.70 s: LABELLED REPLAY 1/4 sight-chase-lunge-hit f74-103; 12.70-19.50 s: HELD FRAME sight-chase-lunge-hit f92 |
| B17 | 4:59.93 | 22.20 s | GRAPHIC · GodotDevWorkbench | Sequence._tick; line 12; line 16; line 19 |
| B18 | 5:22.13 | 10.03 s | CAPTURE | 0.00-8.00 s: LABELLED REPLAY 1/4 walk-in f110-229; 8.00-10.03 s: HELD FRAME walk-in f225 |
| B19 | 5:32.17 | 19.90 s | GRAPHIC · GodotDevWorkbench | Selector._tick; line 16; line 18, the reset |
| B20 | 5:52.07 | 11.17 s | CAPTURE | 0.00-4.00 s: LABELLED REPLAY 1/4 red-gold-jump f10-69; 4.00-11.17 s: HELD FRAME red-gold-jump f64 |
| B21 | 6:03.23 | 17.70 s | GRAPHIC · GodotDevWorkbench | in_range; line 17; lines 20-21 |
| B22 | 6:20.93 | 10.40 s | CAPTURE | 0.00-4.50 s: HELD FRAME walk-in f60; 4.50-10.40 s: HELD FRAME walk-in f115 |
| B23 | 6:31.33 | 16.37 s | GRAPHIC · GodotDevWorkbench | _enter; line 209; line 214; line 216 |
| B24 | 6:47.70 | 11.33 s | CAPTURE | 0.00-8.07 s: LABELLED REPLAY 1/4 red-gold-jump f60-180; 8.07-11.33 s: HELD FRAME red-gold-jump f180 |
| B25 | 6:59.03 | 19.63 s | GRAPHIC · WalkerGodotSetup | command; runs line; FAIL line highlighted; 3 failures |
| B26 | 7:18.67 | 9.80 s | GRAPHIC · GodotDevWorkbench | the fixed file; line 8; line 19 |
| B27 | 7:28.47 | 9.53 s | GRAPHIC · WalkerGodotSetup | command; runs line; 0 failures highlighted |
| B28 | 7:38.00 | 18.53 s | GRAPHIC · SkillTeardownMechanism | heading; the steps; objective 4 |
| B29 | 7:56.53 | 30.03 s | GRAPHIC · WalkerGodotSetup | the checks prove; they do not prove |
| B30 | 8:26.57 | 20.60 s | GRAPHIC · SkillTeardownMechanism | heading; three changes |
| B31 | 8:47.17 | 10.67 s | GRAPHIC · SkillTeardownMechanism | heading; the two items |
| B32 | 8:57.83 | 30.40 s | GRAPHIC · WalkerGodotSetup | Zhefan; AI; revision |
| B33 | 9:28.23 | 21.53 s | GRAPHIC · ClaudeVerdictArtifact | Verdict; observed; open |
| B34 | 9:49.77 | 26.70 s | GRAPHIC · ClaudeComposerAsk | greeting 'Your turn.'; prompt types; three lines |
| B35 | 10:16.47 | 7.00 s | GRAPHIC · ClaudeTitleOutro | exact title; @NikBearBrown, mascot below |

Total: 10 min 23.47 s, 36 beats.
