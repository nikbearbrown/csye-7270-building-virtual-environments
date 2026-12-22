#!/usr/bin/env bash
# Records the final Movie Maker takes. run1 -> run2 -> run3 -> run4 share one fresh save folder (appdata/film);
# layers uses its own (appdata/film_layers). Nothing else is launched while this runs (focus loss releases held keys).
cd <film-work>/a10/capture-tools
rm -rf ../appdata/film ../appdata/film_layers
for t in run1 run2 run3 run4; do date; ./run_take.sh $t film movie; done
date; SCENE=res://maps/test_all/base.tscn ./run_take.sh layers film_layers movie
date; echo ALLDONE
