// All courses. Format: see Course.swift (one op per line).
let LEVEL_TEXT = """
level Practice Slope|meadow|55
w 6
run 6 0.3
run 6 0.6
bend 40 9 0.8
run 5 0.6
pow slow 0
bend -50 9 0.9
hills 12 1.2 0.35
bend 30 10 0.6
run 6 0.5
goal
level First Turns|meadow|55
w 5
run 5 0.3
bend 70 6 0.8
run 4 0.5
pow grip 1
bend -80 6 0.9
check
w 4
run 5 0.6
bend 60 5 0.7
bend -60 5 0.7
pow time -1
run 4 0.4
check
w 5
bend 90 6 1.0
hills 10 1 0.3
goal
level Rolling Hills|meadow|120
w 5.3
run 5 0.3
w 2.7
run 11 0.5
w 5.3
run 3 0.2
bend 40 10.1 0.9
run 3 0.2
pow shield -1
w 2.7
run 11 0.5
w 5.3
run 3 0.2
bend -60 10.2 0.9
run 8 0.6
w 2.7
run 13 0.5
w 5.3
run 3 0.2
check
bend -30 11.6 0.9
run 3 0.2
pow grip 0
run 8 0.7
w 2.7
run 9 0.5
w 5.3
run 3 0.2
bend 40 7.8 0.6
bend -40 7.8 0.6
bend 60 9.8 0.8
hills 16 1.3 0.52
run 3 0.2
pow slow -1
bend 30 11.3 0.8
run 4 0.3
check
w 2.7
run 13 0.5
w 5.3
run 3 0.2
bend -40 10.8 1.0
run 4 0.7
w 6
run 3 0.2
goal
level Clover Run|meadow|135
w 5.2
run 5 0.3
bend 60 7.7 0.6
bend -60 7.7 0.6
bend 60 10.1 0.8
run 3 0.2
pow shield -1
stream 10 1.1
run 3 0.2
lane -1.4
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
lane -1.3
run 4 0.3
rock 1.17 0.5
rock 2.47 0.6
run 3 0.3
lane 1.3
run 3.5 0.3
rock -1.3 0.55
rock -2.6 0.5
run 2.5 0.2
lane 0
run 2 0.2
pipe 10 1.6 1.5
run 3 0.2
check
stream 8 0.9
run 3 0.2
run 3 0.2
pow slow 1
w 2.6
run 13 0.5
w 5.2
run 3 0.2
hills 14 1.4 0.38
bend -40 11.4 0.9
lane -1.3
run 4 0.3
rock 1.17 0.5
rock 2.47 0.6
run 3 0.3
lane 1.3
run 3.5 0.3
rock -1.3 0.55
rock -2.6 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.6
run 7 0.5
w 5.2
run 3 0.2
check
run 3 0.2
pow time -1
surf mud
run 10 0.4
surf grass
run 2 0.2
bend -60 10.5 0.7
stream 10 0.9
run 3 0.2
lane 1.4
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend -40 10.4 0.6
run 3 0.2
pow grip 0
surf mud
run 10 0.4
surf grass
run 2 0.2
w 6
run 3 0.2
goal
level Brook Crossing|meadow|130
w 5.2
run 5 0.3
surf mud
run 6 0.4
surf grass
run 2 0.2
w 2.6
run 13 0.5
w 5.2
run 3 0.2
run 3 0.2
pow slow 0
pipe 12 1.1 1.3
run 3 0.2
run 6 0.3
w 2.6
run 11 0.5
w 5.2
run 3 0.2
bend -30 11.2 0.7
lane -1.4
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
check
run 3 0.2
pow shield 1
surf mud
run 6 0.4
surf grass
run 2 0.2
stream 6 0.9
run 3 0.2
lane -1.4
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend 40 11.1 0.7
lane -1.3
run 4 0.3
rock 1.17 0.5
rock 2.47 0.6
run 3 0.3
lane 1.3
run 3.5 0.3
rock -1.3 0.55
rock -2.6 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow grip 1
stream 8 1.0
run 3 0.2
w 2.6
run 11 0.5
w 5.2
run 3 0.2
check
pipe 8 1.1 1.3
run 3 0.2
lane -1.3
run 4 0.3
rock 1.17 0.5
rock 2.47 0.6
run 3 0.3
lane 1.3
run 3.5 0.3
rock -1.3 0.55
rock -2.6 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -50 7.7 0.6
bend 50 7.7 0.6
run 3 0.2
pow time 0
stream 8 1.0
run 3 0.2
w 6
run 3 0.2
goal
level Cascade Falls|meadow|220
w 5.1
run 5 0.3
run 3 0.2
river 3 1
run 3 0.2
run 8 0.7
run 3 0.2
pow slow 0
w 2.6
run 11 0.5
w 5.1
run 3 0.2
lane 1.38
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend 60 10.5 0.5
lane 1.27
run 4 0.3
rock -1.15 0.5
rock -2.42 0.6
run 3 0.3
lane -1.27
run 3.5 0.3
rock 1.27 0.55
rock 2.55 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane -1.38
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
check
run 3 0.2
pow shield 0
surf mud
run 8 0.4
surf grass
run 2 0.2
w 2.6
run 9 0.5
w 5.1
run 3 0.2
run 5 2.5
run 4 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
lane 1.38
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time 1
w 2.6
run 7 0.5
w 5.1
run 3 0.2
hills 14 1.5 0.52
check
bend -60 7.6 0.6
bend 60 7.6 0.6
hills 12 1.0 0.45
run 3 0.2
river 3 -1
run 3 0.2
run 3 0.2
pow grip 0
w 2.6
run 9 0.5
w 5.1
run 3 0.2
stream 10 1.2
run 3 0.2
run 5 2.5
run 4 0.2
pipe 8 1.2 1.3
run 3 0.2
check
run 3 0.2
river 5 -1
run 3 0.2
bend -40 7.6 0.6
bend 40 7.6 0.6
w 2.6
run 11 0.5
w 5.1
run 3 0.2
stream 6 1.1
run 3 0.2
surf mud
run 8 0.4
surf grass
run 2 0.2
run 3 0.2
river 5 1
run 3 0.2
surf mud
run 8 0.4
surf grass
run 2 0.2
lane 1.38
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
check
stream 6 1.1
run 3 0.2
run 5 2.5
run 4 0.2
pipe 8 1.2 1.5
run 3 0.2
bend -60 7.6 0.6
bend 60 7.6 0.6
w 2.6
run 9 0.5
w 5.1
run 3 0.2
w 6
run 3 0.2
goal
level Pine Trail|forest|155
w 5.1
run 5 0.3
lane 1.38
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
stream 10 0.9
run 3 0.2
run 3 0.2
pow shield 0
pipe 12 1.4 1.3
run 3 0.2
lane -1.27
run 4 0.3
rock 1.15 0.5
rock 2.42 0.6
run 3 0.3
lane 1.27
run 3.5 0.3
rock -1.27 0.55
rock -2.55 0.5
run 2.5 0.2
lane 0
run 2 0.2
pipe 10 1.4 1.6
run 3 0.2
stream 6 1.1
run 3 0.2
check
lane -1.27
run 4 0.3
rock 1.15 0.5
rock 2.42 0.6
run 3 0.3
lane 1.27
run 3.5 0.3
rock -1.27 0.55
rock -2.55 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow -1
bend 60 7.5 0.6
bend -60 7.5 0.6
w 2.6
run 13 0.5
w 5.1
run 3 0.2
bend -60 7.5 0.6
bend 60 7.5 0.6
pipe 8 1.4 1.5
run 3 0.2
w 2.6
run 9 0.5
w 5.1
run 3 0.2
check
run 3 0.2
pow time 1
surf mud
run 10 0.4
surf grass
run 2 0.2
bend 40 7.5 0.6
bend -40 7.5 0.6
w 2.6
run 13 0.5
w 5.1
run 3 0.2
surf mud
run 8 0.4
surf grass
run 2 0.2
w 2.6
run 13 0.5
w 5.1
run 3 0.2
run 3 0.2
pow grip 1
run 5 2.5
run 4 0.2
bend -40 7.5 0.6
bend 40 7.5 0.6
lane -1.38
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 6
run 3 0.2
goal
level Mossy Hollow|forest|140
w 5.0
run 5 0.3
w 2.5
run 9 0.5
w 5.0
run 3 0.2
pipe 12 1.5 1.5
run 3 0.2
run 3 0.2
pow time -1
surf mud
run 10 0.4
surf grass
run 2 0.2
bend -50 7.4 0.6
bend 50 7.4 0.6
bend -30 9.9 0.6
lane 1.35
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend -60 7.4 0.6
bend 60 7.4 0.6
check
run 3 0.2
pow grip 0
w 2.5
run 7 0.5
w 5.0
run 3 0.2
hills 10 1.1 0.3
bend -30 9.4 0.9
bend 50 7.4 0.6
bend -50 7.4 0.6
surf mud
run 6 0.4
surf grass
run 2 0.2
run 3 0.2
pow slow 0
run 4 0.6
run 3 0.2
river 4 -1
run 3 0.2
w 2.5
run 11 0.5
w 5.0
run 3 0.2
check
bend 50 7.4 0.6
bend -50 7.4 0.6
bend 40 10.3 0.9
run 3 0.2
pow shield 1
w 2.5
run 11 0.5
w 5.0
run 3 0.2
bend 60 7.4 0.6
bend -60 7.4 0.6
bend 30 10.1 0.9
w 6
run 3 0.2
goal
level Fern Gully|forest|150
w 4.9
run 5 0.3
bend 50 9.2 0.9
run 3 0.2
river 3 -1
run 3 0.2
run 3 0.2
pow time -1
pipe 12 1.5 1.6
run 3 0.2
lane -1.32
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -30 10.8 0.7
surf slick
run 8 0.5
surf grass
run 3 0.2
bend -50 7.3 0.6
bend 50 7.3 0.6
run 3 0.2
pow grip -1
w 3.4
run 3 0.2
tube 14 3 -120
w 4.9
run 4 0.2
check
w 2.9
run 3 0.4
bend 50 9.0 0.6
w 4.9
run 3 0.2
w 2.5
run 7 0.5
w 4.9
run 3 0.2
w 2.9
run 3 0.4
bend 50 9.1 0.5
w 4.9
run 3 0.2
bend -60 9.8 0.9
run 3 0.2
pow slow 0
lane 1.23
run 4 0.3
rock -1.1 0.5
rock -2.33 0.6
run 3 0.3
lane -1.23
run 3.5 0.3
rock 1.23 0.55
rock 2.45 0.5
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
pipe 10 1.4 1.4
run 3 0.2
check
w 2.5
run 13 0.5
w 4.9
run 3 0.2
lane -1.32
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow shield 0
surf mud
run 10 0.4
surf grass
run 2 0.2
bend 40 9.3 0.7
run 5 2.5
run 4 0.2
hills 12 1.2 0.4
w 5.9
run 3 0.2
goal
level Timber Chute|forest|155
w 4.9
run 5 0.3
surf slick
run 5 0.5
surf grass
run 3 0.2
surf mud
run 8 0.4
surf grass
run 2 0.2
run 3 0.2
pow time -1
w 2.5
run 11 0.5
w 4.9
run 3 0.2
lane -1.32
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -30 10.6 0.5
run 5 2.5
run 4 0.2
lane -1.32
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 0
lane -1.23
run 4 0.3
rock 1.1 0.5
rock 2.33 0.6
run 3 0.3
lane 1.23
run 3.5 0.3
rock -1.23 0.55
rock -2.45 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
bend 50 9.1 0.7
lane 1.23
run 4 0.3
rock -1.1 0.5
rock -2.33 0.6
run 3 0.3
lane -1.23
run 3.5 0.3
rock 1.23 0.55
rock 2.45 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane 1.32
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend 60 9.3 0.6
run 3 0.2
pow grip -1
w 3.4
run 3 0.2
tube 10 4 -60
w 4.9
run 4 0.2
w 2.5
run 7 0.5
w 4.9
run 3 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
check
stream 8 1.1
run 3 0.2
surf slick
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow shield 0
pipe 10 1.5 1.4
run 3 0.2
hills 12 1.6 0.51
lane 1.23
run 4 0.3
rock -1.1 0.5
rock -2.33 0.6
run 3 0.3
lane -1.23
run 3.5 0.3
rock 1.23 0.55
rock 2.45 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.5
run 11 0.5
w 4.9
run 3 0.2
pipe 10 1.2 1.4
run 3 0.2
w 5.9
run 3 0.2
goal
level Creekside|forest|135
w 4.8
run 5 0.3
run 4 0.4
surf slick
run 6 0.5
surf grass
run 3 0.2
run 3 0.2
pow grip -1
hills 16 1.5 0.51
run 8 0.6
run 5 2.5
run 4 0.2
run 6 0.5
w 2.5
run 9 0.5
w 4.8
run 3 0.2
run 3 0.2
pow time 1
hills 10 1.2 0.4
check
stream 6 1.2
run 3 0.2
w 2.5
run 13 0.5
w 4.8
run 3 0.2
run 5 2.5
run 4 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 1
w 2.9
run 3 0.4
bend 50 10.5 0.8
w 4.8
run 3 0.2
bend -50 9.8 1.0
w 2.5
run 7 0.5
w 4.8
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 60
w 4.8
run 4 0.2
check
run 3 0.2
river 3 1
run 3 0.2
run 3 0.2
pow shield 1
lane 1.3
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.5
run 7 0.5
w 4.8
run 3 0.2
bend -70 10.4 0.7
surf slick
run 5 0.5
surf grass
run 3 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 5.8
run 3 0.2
goal
level Old Growth|forest|240
w 4.8
run 5 0.3
surf slick
run 8 0.5
surf grass
run 3 0.2
w 2.4
run 7 0.5
w 4.8
run 3 0.2
run 3 0.2
pow time 0
bend -50 7.1 0.6
bend 50 7.1 0.6
lane 1.2
run 4 0.3
rock -1.08 0.5
rock -2.28 0.6
run 3 0.3
lane -1.2
run 3.5 0.3
rock 1.2 0.55
rock 2.4 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -50 7.1 0.6
bend 50 7.1 0.6
surf slick
run 5 0.5
surf grass
run 3 0.2
stream 10 0.9
run 3 0.2
check
run 3 0.2
pow grip -1
w 2.4
run 9 0.5
w 4.8
run 3 0.2
pipe 12 1.5 1.6
run 3 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
pipe 12 1.4 1.6
run 3 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow shield 0
w 2.8
run 3 0.4
bend -50 9.1 0.9
w 4.8
run 3 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
check
surf slick
run 8 0.5
surf grass
run 3 0.2
lane -1.3
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
run 3 0.2
pow slow 1
hills 10 1.1 0.35
bend -40 8.8 0.9
run 5 2.5
run 4 0.2
bend 50 7.1 0.6
bend -50 7.1 0.6
run 8 0.5
w 2.4
run 9 0.5
w 4.8
run 3 0.2
check
run 3 0.2
river 5 1
run 3 0.2
w 2.4
run 7 0.5
w 4.8
run 3 0.2
lane 1.3
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 14 3 90
w 4.8
run 4 0.2
run 5 2.5
run 4 0.2
stream 6 1.1
run 3 0.2
w 2.4
run 11 0.5
w 4.8
run 3 0.2
check
bend -50 10.0 1.0
run 5 2.5
run 4 0.2
bend 70 9.4 0.9
w 2.8
run 3 0.4
bend 40 9.2 0.7
w 4.8
run 3 0.2
run 5 2.5
run 4 0.2
bend -30 9.8 0.6
hills 10 1.1 0.47
w 3.4
run 3 0.2
tube 14 4 -60
w 4.8
run 4 0.2
lane -1.2
run 4 0.3
rock 1.08 0.5
rock 2.28 0.6
run 3 0.3
lane 1.2
run 3.5 0.3
rock -1.2 0.55
rock -2.4 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 13 0.5
w 4.8
run 3 0.2
w 5.8
run 3 0.2
goal
level Dusty Ridge|desert|165
w 4.7
run 5 0.3
w 3.4
run 3 0.2
tube 12 4 60
w 4.7
run 4 0.2
lane -1.18
run 4 0.3
rock 1.06 0.5
rock 2.23 0.6
run 3 0.3
lane 1.18
run 3.5 0.3
rock -1.18 0.55
rock -2.35 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow shield -1
w 2.4
run 13 0.5
w 4.7
run 3 0.2
bend -50 7.0 0.6
bend 50 7.0 0.6
lane 1.27
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
check
surf slick
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow grip 0
run 8 0.5
bend -40 9.8 0.8
w 2.4
run 13 0.5
w 4.7
run 3 0.2
lane 1.27
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 12 4 -90
w 4.7
run 4 0.2
run 3 0.2
pow time -1
hills 12 1.6 0.43
check
bend 50 7.0 0.6
bend -50 7.0 0.6
w 2.4
run 11 0.5
w 4.7
run 3 0.2
pipe 8 1.6 1.3
run 3 0.2
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 0
bend 50 7.0 0.6
bend -50 7.0 0.6
bend 30 8.5 0.7
w 2.4
run 7 0.5
w 4.7
run 3 0.2
hills 12 1.4 0.45
check
run 5 2.5
run 4 0.2
w 3.4
run 3 0.2
tube 14 3 120
w 4.7
run 4 0.2
w 2.4
run 13 0.5
w 4.7
run 3 0.2
w 5.7
run 3 0.2
goal
level Red Rock|desert|170
w 4.7
run 5 0.3
w 2.4
run 11 0.5
w 4.7
run 3 0.2
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow shield -1
lane -1.18
run 4 0.3
rock 1.06 0.5
rock 2.23 0.6
run 3 0.3
lane 1.18
run 3.5 0.3
rock -1.18 0.55
rock -2.35 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 13 0.5
w 4.7
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 60
w 4.7
run 4 0.2
check
lane -1.18
run 4 0.3
rock 1.06 0.5
rock 2.23 0.6
run 3 0.3
lane 1.18
run 3.5 0.3
rock -1.18 0.55
rock -2.35 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -40 6.9 0.6
bend 40 6.9 0.6
run 3 0.2
pow grip 0
w 2.4
run 9 0.5
w 4.7
run 3 0.2
pipe 8 1.2 1.3
run 3 0.2
hills 16 1.4 0.46
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
lane 1.18
run 4 0.3
rock -1.06 0.5
rock -2.23 0.6
run 3 0.3
lane -1.18
run 3.5 0.3
rock 1.18 0.55
rock 2.35 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
run 3 0.2
pow time -1
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 11 0.5
w 4.7
run 3 0.2
w 2.8
run 3 0.4
bend -40 8.4 0.7
w 4.7
run 3 0.2
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -50 6.9 0.6
bend 50 6.9 0.6
run 3 0.2
pow slow 1
lane -1.27
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 10 4 -90
w 4.7
run 4 0.2
check
w 2.4
run 11 0.5
w 4.7
run 3 0.2
hills 14 1.3 0.33
w 2.4
run 7 0.5
w 4.7
run 3 0.2
pipe 8 1.3 1.5
run 3 0.2
lane 1.27
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 5.7
run 3 0.2
goal
level Dry Wash|desert|165
w 4.6
run 5 0.3
lane 1.15
run 4 0.3
rock -1.03 0.5
rock -2.18 0.6
run 3 0.3
lane -1.15
run 3.5 0.3
rock 1.15 0.55
rock 2.3 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 7 0.5
w 4.6
run 3 0.2
run 3 0.2
pow time 1
w 2.8
run 3 0.4
bend 30 8.7 0.5
w 4.6
run 3 0.2
lane -1.24
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 7 0.5
w 4.6
run 3 0.2
w 2.8
run 3 0.4
bend 50 9.1 0.8
w 4.6
run 3 0.2
w 2.4
run 11 0.5
w 4.6
run 3 0.2
check
run 3 0.2
pow shield -1
lane 1.24
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend -60 6.8 0.6
bend 60 6.8 0.6
lane 1.24
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 5 0.5
pipe 8 1.0 1.4
run 3 0.2
run 3 0.2
pow slow 0
lane -1.15
run 4 0.3
rock 1.03 0.5
rock 2.18 0.6
run 3 0.3
lane 1.15
run 3.5 0.3
rock -1.15 0.55
rock -2.3 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -30 8.9 0.9
pipe 10 1.1 1.4
run 3 0.2
check
surf slick
run 5 0.5
surf grass
run 3 0.2
w 2.4
run 11 0.5
w 4.6
run 3 0.2
run 3 0.2
pow grip -1
lane 1.24
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.8
run 3 0.4
bend 40 8.5 0.7
w 4.6
run 3 0.2
bend -50 9.6 0.5
w 2.4
run 7 0.5
w 4.6
run 3 0.2
lane -1.15
run 4 0.3
rock 1.03 0.5
rock 2.18 0.6
run 3 0.3
lane 1.15
run 3.5 0.3
rock -1.15 0.55
rock -2.3 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -40 8.4 0.6
lane -1.15
run 4 0.3
rock 1.03 0.5
rock 2.18 0.6
run 3 0.3
lane 1.15
run 3.5 0.3
rock -1.15 0.55
rock -2.3 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 40 8.5 1.0
w 5.6
run 3 0.2
goal
level Slot Canyon|desert|165
w 4.5
run 5 0.3
surf slick
run 8 0.5
surf grass
run 3 0.2
lane -1.22
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow grip -1
w 3.4
run 3 0.2
tube 14 3 90
w 4.5
run 4 0.2
pipe 10 1.3 1.2
run 3 0.2
bend -40 8.4 0.6
surf slick
run 6 0.5
surf grass
run 3 0.2
bend -40 6.7 0.6
bend 40 6.7 0.6
check
run 3 0.2
pow slow 0
bend -70 9.6 0.7
w 2.4
run 9 0.5
w 4.5
run 3 0.2
lane -1.12
run 4 0.3
rock 1.01 0.5
rock 2.14 0.6
run 3 0.3
lane 1.12
run 3.5 0.3
rock -1.12 0.55
rock -2.25 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane 1.22
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.4
run 7 0.5
w 4.5
run 3 0.2
run 3 0.2
pow shield 1
hills 10 1.4 0.51
lane -1.12
run 4 0.3
rock 1.01 0.5
rock 2.14 0.6
run 3 0.3
lane 1.12
run 3.5 0.3
rock -1.12 0.55
rock -2.25 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
w 2.4
run 13 0.5
w 4.5
run 3 0.2
pipe 8 1.3 1.5
run 3 0.2
lane -1.22
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time 1
run 5 2.5
run 4 0.2
w 2.4
run 11 0.5
w 4.5
run 3 0.2
pipe 12 1.5 1.3
run 3 0.2
bend -30 8.4 0.6
run 5 2.5
run 4 0.2
check
run 7 0.6
bend -40 9.2 0.8
run 7 0.4
run 5 2.5
run 4 0.2
w 5.5
run 3 0.2
goal
level Mesa Drop|desert|170
w 4.5
run 5 0.3
w 2.6999999999999997
run 3 0.4
bend -40 8.3 0.7
w 4.5
run 3 0.2
pipe 12 1.3 1.5
run 3 0.2
run 3 0.2
pow time -1
lane -1.12
run 4 0.3
rock 1.01 0.5
rock 2.14 0.6
run 3 0.3
lane 1.12
run 3.5 0.3
rock -1.12 0.55
rock -2.25 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.6999999999999997
run 3 0.4
bend -40 8.3 1.0
w 4.5
run 3 0.2
pipe 12 1.5 1.5
run 3 0.2
w 2.3
run 13 0.5
w 4.5
run 3 0.2
check
w 3.4
run 3 0.2
tube 10 3 60
w 4.5
run 4 0.2
run 3 0.2
pow shield 1
lane -1.22
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.6999999999999997
run 3 0.4
bend -30 9.0 0.8
w 4.5
run 3 0.2
pipe 10 1.5 1.3
run 3 0.2
hills 10 1.2 0.43
surf slick
run 6 0.5
surf grass
run 3 0.2
run 3 0.2
pow slow -1
w 2.3
run 9 0.5
w 4.5
run 3 0.2
check
w 2.6999999999999997
run 3 0.4
bend 30 9.1 0.7
w 4.5
run 3 0.2
w 2.3
run 11 0.5
w 4.5
run 3 0.2
lane -1.12
run 4 0.3
rock 1.01 0.5
rock 2.14 0.6
run 3 0.3
lane 1.12
run 3.5 0.3
rock -1.12 0.55
rock -2.25 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 40 6.6 0.6
bend -40 6.6 0.6
run 3 0.2
pow grip 0
bend 70 8.0 0.6
hills 14 1.0 0.37
bend 40 8.3 0.9
surf slick
run 5 0.5
surf grass
run 3 0.2
check
lane -1.22
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -40 6.6 0.6
bend 40 6.6 0.6
pipe 8 1.1 1.4
run 3 0.2
bend -30 9.3 0.8
w 2.6999999999999997
run 3 0.4
bend -50 9.0 0.8
w 4.5
run 3 0.2
w 5.5
run 3 0.2
goal
level Cactus Flats|desert|285
w 4.4
run 5 0.3
lane 1.19
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 13 0.5
w 4.4
run 3 0.2
run 3 0.2
pow shield 1
run 5 2.5
run 4 0.2
w 2.6999999999999997
run 3 0.4
bend -40 9.3 0.9
w 4.4
run 3 0.2
lane -1.19
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend 50 6.5 0.6
bend -50 6.5 0.6
hills 10 1.6 0.32
run 3 0.2
pow slow 0
bend 60 8.9 0.7
check
w 2.6999999999999997
run 3 0.4
bend 30 8.2 1.0
w 4.4
run 3 0.2
lane 1.1
run 4 0.3
rock -0.99 0.5
rock -2.09 0.6
run 3 0.3
lane -1.1
run 3.5 0.3
rock 1.1 0.55
rock 2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 7 0.5
w 4.4
run 3 0.2
surf slick
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow grip -1
lane 1.19
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 7 0.6
lane 1.1
run 4 0.3
rock -0.99 0.5
rock -2.09 0.6
run 3 0.3
lane -1.1
run 3.5 0.3
rock 1.1 0.55
rock 2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
hills 10 1.0 0.51
check
run 5 2.5
run 4 0.2
run 3 0.2
pow time 0
w 2.3
run 11 0.5
w 4.4
run 3 0.2
run 5 2.5
run 4 0.2
w 2.6999999999999997
run 3 0.4
bend 40 9.1 0.5
w 4.4
run 3 0.2
w 2.3
run 13 0.5
w 4.4
run 3 0.2
hills 10 1.0 0.54
lane 1.19
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 12 3 -120
w 4.4
run 4 0.2
check
w 2.3
run 11 0.5
w 4.4
run 3 0.2
w 2.6999999999999997
run 3 0.4
bend 30 8.9 0.6
w 4.4
run 3 0.2
run 5 2.5
run 4 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
w 2.3
run 11 0.5
w 4.4
run 3 0.2
bend 60 6.5 0.6
bend -60 6.5 0.6
hills 16 1.2 0.41
check
w 2.6999999999999997
run 3 0.4
bend 30 9.8 0.8
w 4.4
run 3 0.2
w 2.3
run 9 0.5
w 4.4
run 3 0.2
lane -1.1
run 4 0.3
rock 0.99 0.5
rock 2.09 0.6
run 3 0.3
lane 1.1
run 3.5 0.3
rock -1.1 0.55
rock -2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.6999999999999997
run 3 0.4
bend 40 8.3 0.7
w 4.4
run 3 0.2
lane 1.19
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
lane -1.1
run 4 0.3
rock 0.99 0.5
rock 2.09 0.6
run 3 0.3
lane 1.1
run 3.5 0.3
rock -1.1 0.55
rock -2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 12 3 -90
w 4.4
run 4 0.2
check
run 6 0.5
bend -50 6.5 0.6
bend 50 6.5 0.6
w 2.3
run 9 0.5
w 4.4
run 3 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
hills 10 1.2 0.44
bend -70 9.0 0.9
w 2.3
run 13 0.5
w 4.4
run 3 0.2
w 3.4
run 3 0.2
tube 10 3 60
w 4.4
run 4 0.2
hills 12 1.4 0.3
w 5.4
run 3 0.2
goal
level Boardwalk|coast|180
w 4.4
run 5 0.3
bend 70 8.7 0.6
w 3.4
run 3 0.2
tube 10 3 -60
w 4.4
run 4 0.2
run 3 0.2
pow grip 0
run 3 0.2
river 3 1
run 3 0.2
run 5 2.5
run 4 0.2
w 2.3
run 9 0.5
w 4.4
run 3 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
w 2.6999999999999997
run 3 0.4
bend 50 9.5 0.7
w 4.4
run 3 0.2
check
run 3 0.2
pow time 1
w 2.3
run 13 0.5
w 4.4
run 3 0.2
lane 1.19
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
lane 1.1
run 4 0.3
rock -0.99 0.5
rock -2.09 0.6
run 3 0.3
lane -1.1
run 3.5 0.3
rock 1.1 0.55
rock 2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.6999999999999997
run 3 0.4
bend -40 8.0 0.7
w 4.4
run 3 0.2
surf mud
run 6 0.4
surf grass
run 2 0.2
run 3 0.2
pow slow 0
bend 40 6.5 0.6
bend -40 6.5 0.6
bend 50 8.2 0.7
hills 16 1.3 0.31
check
stream 10 1.0
run 3 0.2
bend -30 8.6 1.0
run 3 0.2
pow shield 0
hills 10 1.0 0.4
w 2.6999999999999997
run 3 0.4
bend -30 9.3 0.6
w 4.4
run 3 0.2
lane 1.1
run 4 0.3
rock -0.99 0.5
rock -2.09 0.6
run 3 0.3
lane -1.1
run 3.5 0.3
rock 1.1 0.55
rock 2.2 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 9 0.5
w 4.4
run 3 0.2
bend 40 6.5 0.6
bend -40 6.5 0.6
w 3.4
run 3 0.2
tube 12 3 -60
w 4.4
run 4 0.2
check
w 2.3
run 13 0.5
w 4.4
run 3 0.2
bend 50 9.3 0.5
w 2.3
run 7 0.5
w 4.4
run 3 0.2
run 3 0.2
river 5 1
run 3 0.2
hills 16 1.4 0.47
w 5.4
run 3 0.2
goal
level Tide Pools|coast|180
w 4.3
run 5 0.3
stream 8 0.8
run 3 0.2
run 7 0.5
run 3 0.2
pow grip 0
lane -1.07
run 4 0.3
rock 0.97 0.5
rock 2.04 0.6
run 3 0.3
lane 1.07
run 3.5 0.3
rock -1.07 0.55
rock -2.15 0.5
run 2.5 0.2
lane 0
run 2 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
w 2.3
run 13 0.5
w 4.3
run 3 0.2
bend 70 8.5 0.8
surf mud
run 10 0.4
surf grass
run 2 0.2
check
run 3 0.2
pow shield 1
stream 10 1.1
run 3 0.2
run 3 0.2
river 5 -1
run 3 0.2
w 2.3
run 11 0.5
w 4.3
run 3 0.2
bend -50 6.4 0.6
bend 50 6.4 0.6
w 2.3
run 9 0.5
w 4.3
run 3 0.2
run 3 0.2
pow time 1
bend -60 7.6 0.6
w 3.4
run 3 0.2
tube 10 3 -60
w 4.3
run 4 0.2
check
w 2.3
run 9 0.5
w 4.3
run 3 0.2
stream 8 1.1
run 3 0.2
bend 60 6.4 0.6
bend -60 6.4 0.6
run 3 0.2
pow slow 0
surf slick
run 6 0.5
surf grass
run 3 0.2
stream 6 1.2
run 3 0.2
run 3 0.2
river 4 1
run 3 0.2
hills 16 1.4 0.35
lane 1.07
run 4 0.3
rock -0.97 0.5
rock -2.04 0.6
run 3 0.3
lane -1.07
run 3.5 0.3
rock 1.07 0.55
rock 2.15 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
surf mud
run 10 0.4
surf grass
run 2 0.2
w 2.3
run 9 0.5
w 4.3
run 3 0.2
bend 30 7.7 0.8
run 3 0.2
river 5 -1
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 60
w 4.3
run 4 0.2
lane -1.07
run 4 0.3
rock 0.97 0.5
rock 2.04 0.6
run 3 0.3
lane 1.07
run 3.5 0.3
rock -1.07 0.55
rock -2.15 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 9 0.5
w 4.3
run 3 0.2
w 5.3
run 3 0.2
goal
level Driftwood|coast|175
w 4.3
run 5 0.3
bend -50 6.3 0.6
bend 50 6.3 0.6
lane 1.07
run 4 0.3
rock -0.97 0.5
rock -2.04 0.6
run 3 0.3
lane -1.07
run 3.5 0.3
rock 1.07 0.55
rock 2.15 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow -1
w 2.6
run 3 0.4
bend 40 9.2 0.7
w 4.3
run 3 0.2
bend -60 6.3 0.6
bend 60 6.3 0.6
run 7 0.6
run 3 0.2
river 5 1
run 3 0.2
w 2.6
run 3 0.4
bend -50 9.2 1.0
w 4.3
run 3 0.2
check
run 3 0.2
pow shield 1
w 2.2
run 13 0.5
w 4.3
run 3 0.2
surf mud
run 6 0.4
surf grass
run 2 0.2
lane 1.07
run 4 0.3
rock -0.97 0.5
rock -2.04 0.6
run 3 0.3
lane -1.07
run 3.5 0.3
rock 1.07 0.55
rock 2.15 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 14 4 90
w 4.3
run 4 0.2
bend -60 6.3 0.6
bend 60 6.3 0.6
run 3 0.2
pow grip 0
bend -40 8.4 0.8
check
pipe 8 1.4 1.6
run 3 0.2
bend -60 6.3 0.6
bend 60 6.3 0.6
w 2.2
run 13 0.5
w 4.3
run 3 0.2
stream 10 1.2
run 3 0.2
run 3 0.2
pow time -1
run 3 0.2
river 3 -1
run 3 0.2
lane 1.16
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
pipe 8 1.6 1.4
run 3 0.2
check
bend -80 9.3 0.8
run 3 0.2
river 4 1
run 3 0.2
bend 50 6.3 0.6
bend -50 6.3 0.6
bend 50 8.7 0.6
lane 1.16
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 7 0.4
lane 1.16
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.6
run 3 0.4
bend -40 9.4 0.9
w 4.3
run 3 0.2
w 5.3
run 3 0.2
goal
level Sea Cliff|coast|170
w 4.2
run 5 0.3
run 7 0.4
run 3 0.2
river 5 1
run 3 0.2
run 3 0.2
pow grip -1
lane -1.05
run 4 0.3
rock 0.95 0.5
rock 1.99 0.6
run 3 0.3
lane 1.05
run 3.5 0.3
rock -1.05 0.55
rock -2.1 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
bend -40 6.2 0.6
bend 40 6.2 0.6
bend -70 7.9 1.0
lane 1.05
run 4 0.3
rock -0.95 0.5
rock -1.99 0.6
run 3 0.3
lane -1.05
run 3.5 0.3
rock 1.05 0.55
rock 2.1 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time 1
run 5 2.5
run 4 0.2
check
hills 12 1.2 0.43
bend 80 7.5 0.8
lane 1.05
run 4 0.3
rock -0.95 0.5
rock -1.99 0.6
run 3 0.3
lane -1.05
run 3.5 0.3
rock 1.05 0.55
rock 2.1 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.2
run 13 0.5
w 4.2
run 3 0.2
run 3 0.2
pow shield 1
surf slick
run 5 0.5
surf grass
run 3 0.2
w 2.2
run 13 0.5
w 4.2
run 3 0.2
run 5 2.5
run 4 0.2
check
w 2.6
run 3 0.4
bend -50 8.8 0.6
w 4.2
run 3 0.2
bend 40 8.7 0.6
run 3 0.2
pow slow -1
w 3.4
run 3 0.2
tube 10 3 90
w 4.2
run 4 0.2
w 2.6
run 3 0.4
bend -30 7.9 0.7
w 4.2
run 3 0.2
bend -80 7.6 0.5
run 3 0.2
river 3 -1
run 3 0.2
bend -40 6.2 0.6
bend 40 6.2 0.6
run 7 0.3
run 5 2.5
run 4 0.2
check
bend 30 7.3 0.7
lane -1.05
run 4 0.3
rock 0.95 0.5
rock 1.99 0.6
run 3 0.3
lane 1.05
run 3.5 0.3
rock -1.05 0.55
rock -2.1 0.5
run 2.5 0.2
lane 0
run 2 0.2
stream 10 0.9
run 3 0.2
w 2.6
run 3 0.4
bend 40 7.5 0.7
w 4.2
run 3 0.2
run 5 0.7
hills 12 1.1 0.3
w 5.2
run 3 0.2
goal
level Lighthouse Run|coast|180
w 4.1
run 5 0.3
w 2.2
run 7 0.5
w 4.1
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 60
w 4.1
run 4 0.2
run 3 0.2
pow grip -1
lane 1.02
run 4 0.3
rock -0.92 0.5
rock -1.95 0.6
run 3 0.3
lane -1.02
run 3.5 0.3
rock 1.02 0.55
rock 2.05 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -50 6.1 0.6
bend 50 6.1 0.6
lane -1.02
run 4 0.3
rock 0.92 0.5
rock 1.95 0.6
run 3 0.3
lane 1.02
run 3.5 0.3
rock -1.02 0.55
rock -2.05 0.5
run 2.5 0.2
lane 0
run 2 0.2
hills 10 1.3 0.5
check
w 2.6
run 3 0.4
bend -30 9.0 0.7
w 4.1
run 3 0.2
run 3 0.2
pow slow -1
run 5 2.5
run 4 0.2
w 2.6
run 3 0.4
bend -30 7.9 0.5
w 4.1
run 3 0.2
bend 50 6.1 0.6
bend -50 6.1 0.6
surf mud
run 8 0.4
surf grass
run 2 0.2
lane -1.11
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time 0
surf slick
run 8 0.5
surf grass
run 3 0.2
w 2.2
run 11 0.5
w 4.1
run 3 0.2
check
run 3 0.2
river 5 -1
run 3 0.2
stream 10 0.9
run 3 0.2
w 3.4
run 3 0.2
tube 10 4 60
w 4.1
run 4 0.2
run 3 0.2
pow shield 0
run 5 2.5
run 4 0.2
run 6 0.5
surf slick
run 6 0.5
surf grass
run 3 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
run 3 0.2
river 4 1
run 3 0.2
check
pipe 10 1.3 1.5
run 3 0.2
lane 1.02
run 4 0.3
rock -0.92 0.5
rock -1.95 0.6
run 3 0.3
lane -1.02
run 3.5 0.3
rock 1.02 0.55
rock 2.05 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
w 2.6
run 3 0.4
bend -50 7.8 1.0
w 4.1
run 3 0.2
run 3 0.2
river 3 1
run 3 0.2
w 2.6
run 3 0.4
bend -40 7.6 0.6
w 4.1
run 3 0.2
hills 12 1.3 0.46
w 2.6
run 3 0.4
bend -30 8.4 0.9
w 4.1
run 3 0.2
hills 12 1.6 0.37
w 5.1
run 3 0.2
goal
level Breakwater|coast|275
w 4.1
run 5 0.3
w 2.2
run 13 0.5
w 4.1
run 3 0.2
hills 14 1.1 0.53
run 3 0.2
pow time 1
w 2.2
run 9 0.5
w 4.1
run 3 0.2
lane 1.11
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.2
run 13 0.5
w 4.1
run 3 0.2
pipe 12 1.2 1.5
run 3 0.2
check
run 3 0.2
river 4 1
run 3 0.2
run 3 0.2
pow shield 0
lane 1.11
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 8 0.5
w 2.2
run 11 0.5
w 4.1
run 3 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
bend -40 6.0 0.6
bend 40 6.0 0.6
run 3 0.2
pow slow 0
run 4 0.3
stream 10 1.0
run 3 0.2
bend -30 7.3 1.0
surf mud
run 10 0.4
surf grass
run 2 0.2
check
bend -50 7.4 0.5
run 3 0.2
pow grip 1
stream 6 1.1
run 3 0.2
bend 50 7.8 0.8
run 3 0.2
river 4 -1
run 3 0.2
bend 50 7.2 0.7
w 2.6
run 3 0.4
bend -30 8.7 0.6
w 4.1
run 3 0.2
bend -60 6.0 0.6
bend 60 6.0 0.6
run 5 2.5
run 4 0.2
run 3 0.2
river 4 1
run 3 0.2
lane 1.11
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
check
bend -40 6.0 0.6
bend 40 6.0 0.6
bend -30 8.7 1.0
w 2.6
run 3 0.4
bend -30 8.5 0.9
w 4.1
run 3 0.2
run 3 0.2
river 4 -1
run 3 0.2
bend 40 6.0 0.6
bend -40 6.0 0.6
lane -1.02
run 4 0.3
rock 0.92 0.5
rock 1.95 0.6
run 3 0.3
lane 1.02
run 3.5 0.3
rock -1.02 0.55
rock -2.05 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.2
run 9 0.5
w 4.1
run 3 0.2
w 2.6
run 3 0.4
bend 40 8.0 1.0
w 4.1
run 3 0.2
pipe 12 1.3 1.3
run 3 0.2
check
lane 1.02
run 4 0.3
rock -0.92 0.5
rock -1.95 0.6
run 3 0.3
lane -1.02
run 3.5 0.3
rock 1.02 0.55
rock 2.05 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 14 3 90
w 4.1
run 4 0.2
bend -80 9.0 0.8
run 3 0.2
river 3 1
run 3 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
w 2.2
run 11 0.5
w 4.1
run 3 0.2
surf mud
run 8 0.4
surf grass
run 2 0.2
check
run 5 2.5
run 4 0.2
run 6 0.5
surf mud
run 10 0.4
surf grass
run 2 0.2
bend -50 7.9 0.7
w 2.6
run 3 0.4
bend 40 8.6 0.5
w 4.1
run 3 0.2
bend 40 6.0 0.6
bend -40 6.0 0.6
stream 6 1.0
run 3 0.2
lane 1.11
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.2
run 11 0.5
w 4.1
run 3 0.2
surf mud
run 10 0.4
surf grass
run 2 0.2
stream 10 0.9
run 3 0.2
w 5.1
run 3 0.2
goal
level First Snow|ice|170
w 4.0
run 5 0.3
bend 40 5.9 0.6
bend -40 5.9 0.6
w 2.2
run 13 0.5
w 4.0
run 3 0.2
run 3 0.2
pow shield -1
pipe 8 1.4 1.2
run 3 0.2
stream 8 1.2
run 3 0.2
hills 12 1.1 0.49
run 5 2.5
run 4 0.2
run 3 0.2
river 4 1
run 3 0.2
run 3 0.2
pow slow -1
w 2.2
run 11 0.5
w 4.0
run 3 0.2
check
run 3 0.2
river 4 -1
run 3 0.2
w 2.2
run 7 0.5
w 4.0
run 3 0.2
run 4 0.5
run 3 0.2
river 3 1
run 3 0.2
run 3 0.2
pow grip -1
surf ice
run 5 0.5
surf grass
run 3 0.2
bend -50 5.9 0.6
bend 50 5.9 0.6
stream 10 0.9
run 3 0.2
run 3 0.2
river 4 -1
run 3 0.2
pipe 10 1.1 1.6
run 3 0.2
check
run 3 0.2
pow time -1
surf ice
run 6 0.5
surf grass
run 3 0.2
run 3 0.2
river 5 1
run 3 0.2
surf ice
run 5 0.5
surf grass
run 3 0.2
w 2.2
run 7 0.5
w 4.0
run 3 0.2
lane -1.0
run 4 0.3
rock 0.9 0.5
rock 1.9 0.6
run 3 0.3
lane 1.0
run 3.5 0.3
rock -1.0 0.55
rock -2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 14 4 60
w 4.0
run 4 0.2
surf slick
run 5 0.5
surf grass
run 3 0.2
bend -40 8.9 0.9
check
lane -1.0
run 4 0.3
rock 0.9 0.5
rock 1.9 0.6
run 3 0.3
lane 1.0
run 3.5 0.3
rock -1.0 0.55
rock -2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 40 5.9 0.6
bend -40 5.9 0.6
bend 40 7.6 1.0
lane 1.0
run 4 0.3
rock -0.9 0.5
rock -1.9 0.6
run 3 0.3
lane -1.0
run 3.5 0.3
rock 1.0 0.55
rock 2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
w 2.2
run 11 0.5
w 4.0
run 3 0.2
pipe 8 1.6 1.6
run 3 0.2
w 5.0
run 3 0.2
goal
level Frozen Creek|ice|175
w 4.0
run 5 0.3
run 4 0.5
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow slow -1
bend -60 5.9 0.6
bend 60 5.9 0.6
lane 1.0
run 4 0.3
rock -0.9 0.5
rock -1.9 0.6
run 3 0.3
lane -1.0
run 3.5 0.3
rock 1.0 0.55
rock 2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.1
run 9 0.5
w 4.0
run 3 0.2
run 3 0.2
river 5 -1
run 3 0.2
pipe 8 1.3 1.3
run 3 0.2
run 3 0.2
pow grip -1
lane 1.08
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
check
stream 10 1.0
run 3 0.2
bend -50 8.5 0.8
bend 40 5.9 0.6
bend -40 5.9 0.6
bend 30 7.8 0.9
run 3 0.2
pow shield 1
w 2.5
run 3 0.4
bend -50 7.9 0.6
w 4.0
run 3 0.2
run 3 0.2
river 5 -1
run 3 0.2
lane 1.0
run 4 0.3
rock -0.9 0.5
rock -1.9 0.6
run 3 0.3
lane -1.0
run 3.5 0.3
rock 1.0 0.55
rock 2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
stream 8 0.9
run 3 0.2
run 5 2.5
run 4 0.2
check
run 3 0.2
pow time 0
w 2.1
run 7 0.5
w 4.0
run 3 0.2
w 2.5
run 3 0.4
bend 30 7.0 0.5
w 4.0
run 3 0.2
bend 60 5.9 0.6
bend -60 5.9 0.6
pipe 12 1.3 1.5
run 3 0.2
w 2.5
run 3 0.4
bend -30 7.6 0.8
w 4.0
run 3 0.2
run 8 0.6
w 2.1
run 11 0.5
w 4.0
run 3 0.2
w 2.5
run 3 0.4
bend 40 7.1 0.8
w 4.0
run 3 0.2
check
stream 10 1.1
run 3 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
bend 70 8.3 0.9
stream 6 0.8
run 3 0.2
bend -40 5.9 0.6
bend 40 5.9 0.6
lane 1.0
run 4 0.3
rock -0.9 0.5
rock -1.9 0.6
run 3 0.3
lane -1.0
run 3.5 0.3
rock 1.0 0.55
rock 2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.1
run 7 0.5
w 4.0
run 3 0.2
lane -1.0
run 4 0.3
rock 0.9 0.5
rock 1.9 0.6
run 3 0.3
lane 1.0
run 3.5 0.3
rock -1.0 0.55
rock -2.0 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 5.0
run 3 0.2
goal
level Thin Ice|ice|185
w 3.9
run 5 0.3
bend 40 5.8 0.6
bend -40 5.8 0.6
lane -1.05
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow grip -1
lane -0.97
run 4 0.3
rock 0.88 0.5
rock 1.85 0.6
run 3 0.3
lane 0.97
run 3.5 0.3
rock -0.97 0.55
rock -1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane 1.05
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
w 2.5
run 3 0.4
bend 40 7.4 0.9
w 3.9
run 3 0.2
pipe 12 1.5 1.6
run 3 0.2
run 3 0.2
pow time 0
bend -30 7.3 0.6
check
lane 0.97
run 4 0.3
rock -0.88 0.5
rock -1.85 0.6
run 3 0.3
lane -0.97
run 3.5 0.3
rock 0.97 0.55
rock 1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
surf ice
run 5 0.5
surf grass
run 3 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
w 2.5
run 3 0.4
bend 40 7.0 0.8
w 3.9
run 3 0.2
run 3 0.2
pow shield 1
pipe 12 1.3 1.5
run 3 0.2
w 2.1
run 9 0.5
w 3.9
run 3 0.2
hills 10 1.5 0.53
w 2.5
run 3 0.4
bend -50 6.9 0.6
w 3.9
run 3 0.2
check
lane 1.05
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 1
run 3 0.2
river 3 1
run 3 0.2
run 8 0.4
lane -0.97
run 4 0.3
rock 0.88 0.5
rock 1.85 0.6
run 3 0.3
lane 0.97
run 3.5 0.3
rock -0.97 0.55
rock -1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.5
run 3 0.4
bend 40 7.5 0.7
w 3.9
run 3 0.2
bend -50 5.8 0.6
bend 50 5.8 0.6
surf ice
run 8 0.5
surf grass
run 3 0.2
lane 0.97
run 4 0.3
rock -0.88 0.5
rock -1.85 0.6
run 3 0.3
lane -0.97
run 3.5 0.3
rock 0.97 0.55
rock 1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
run 5 2.5
run 4 0.2
hills 12 1.4 0.41
w 3.4
run 3 0.2
tube 14 3 -90
w 3.9
run 4 0.2
lane 1.05
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
w 2.5
run 3 0.4
bend -40 7.5 0.9
w 3.9
run 3 0.2
bend 40 5.8 0.6
bend -40 5.8 0.6
lane 1.05
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 4.9
run 3 0.2
goal
level Glacier Run|ice|180
w 3.9
run 5 0.3
lane -1.05
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
lane 0.97
run 4 0.3
rock -0.88 0.5
rock -1.85 0.6
run 3 0.3
lane -0.97
run 3.5 0.3
rock 0.97 0.55
rock 1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 1
bend 30 7.8 0.8
w 2.1
run 13 0.5
w 3.9
run 3 0.2
lane 1.05
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 6 0.4
hills 12 1.3 0.51
run 3 0.2
pow shield 1
stream 8 0.9
run 3 0.2
check
bend -90 7.9 0.8
lane -1.05
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.1
run 13 0.5
w 3.9
run 3 0.2
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow time 1
stream 10 0.8
run 3 0.2
surf ice
run 8 0.5
surf grass
run 3 0.2
bend 40 6.7 0.6
w 2.1
run 11 0.5
w 3.9
run 3 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
run 3 0.2
pow grip -1
w 2.1
run 7 0.5
w 3.9
run 3 0.2
bend -50 7.8 0.7
w 2.1
run 9 0.5
w 3.9
run 3 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
bend 70 7.2 0.8
run 3 0.2
river 3 -1
run 3 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
lane -0.97
run 4 0.3
rock 0.88 0.5
rock 1.85 0.6
run 3 0.3
lane 0.97
run 3.5 0.3
rock -0.97 0.55
rock -1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
run 5 2.5
run 4 0.2
lane 0.97
run 4 0.3
rock -0.88 0.5
rock -1.85 0.6
run 3 0.3
lane -0.97
run 3.5 0.3
rock 0.97 0.55
rock 1.95 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
run 3 0.2
river 3 1
run 3 0.2
surf ice
run 5 0.5
surf grass
run 3 0.2
w 2.1
run 11 0.5
w 3.9
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 60
w 3.9
run 4 0.2
run 6 0.5
w 2.5
run 3 0.4
bend -40 6.8 0.6
w 3.9
run 3 0.2
w 4.9
run 3 0.2
goal
level White Pass|ice|190
w 3.8
run 5 0.3
surf ice
run 6 0.5
surf grass
run 3 0.2
lane 0.95
run 4 0.3
rock -0.85 0.5
rock -1.8 0.6
run 3 0.3
lane -0.95
run 3.5 0.3
rock 0.95 0.55
rock 1.9 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow -1
w 3.4
run 3 0.2
tube 10 4 60
w 3.8
run 4 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
run 3 0.2
river 4 1
run 3 0.2
bend -50 5.6 0.6
bend 50 5.6 0.6
bend -80 6.8 0.9
run 3 0.2
pow shield -1
run 3 0.2
river 4 -1
run 3 0.2
check
lane 1.03
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
river 4 -1
run 3 0.2
bend 80 7.0 0.6
w 2.1
run 11 0.5
w 3.8
run 3 0.2
run 3 0.2
pow grip -1
bend -60 5.6 0.6
bend 60 5.6 0.6
run 3 0.2
river 3 1
run 3 0.2
lane 0.95
run 4 0.3
rock -0.85 0.5
rock -1.8 0.6
run 3 0.3
lane -0.95
run 3.5 0.3
rock 0.95 0.55
rock 1.9 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.5
run 3 0.4
bend -40 8.3 0.5
w 3.8
run 3 0.2
check
bend 60 5.6 0.6
bend -60 5.6 0.6
run 3 0.2
pow time 0
lane 1.03
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
river 4 -1
run 3 0.2
w 2.1
run 7 0.5
w 3.8
run 3 0.2
bend 40 7.0 0.8
pipe 10 1.4 1.3
run 3 0.2
w 2.1
run 13 0.5
w 3.8
run 3 0.2
stream 6 1.1
run 3 0.2
lane -0.95
run 4 0.3
rock 0.85 0.5
rock 1.8 0.6
run 3 0.3
lane 0.95
run 3.5 0.3
rock -0.95 0.55
rock -1.9 0.5
run 2.5 0.2
lane 0
run 2 0.2
check
w 2.1
run 13 0.5
w 3.8
run 3 0.2
bend -50 5.6 0.6
bend 50 5.6 0.6
w 2.1
run 11 0.5
w 3.8
run 3 0.2
w 3.4
run 3 0.2
tube 14 3 -120
w 3.8
run 4 0.2
bend 80 7.7 0.5
bend -60 5.6 0.6
bend 60 5.6 0.6
surf slick
run 6 0.5
surf grass
run 3 0.2
check
lane -1.03
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
river 5 -1
run 3 0.2
w 2.5
run 3 0.4
bend -40 7.0 0.6
w 3.8
run 3 0.2
w 4.8
run 3 0.2
goal
level Summit Drop|ice|310
w 3.7
run 5 0.3
w 2.0
run 7 0.5
w 3.7
run 3 0.2
bend -60 6.8 0.9
run 3 0.2
pow shield 1
w 2.0
run 13 0.5
w 3.7
run 3 0.2
w 2.4
run 3 0.4
bend 50 8.1 0.7
w 3.7
run 3 0.2
bend 30 7.1 0.5
surf ice
run 8 0.5
surf grass
run 3 0.2
lane -1.0
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow grip 0
w 2.4
run 3 0.4
bend 30 7.6 0.5
w 3.7
run 3 0.2
w 2.0
run 7 0.5
w 3.7
run 3 0.2
check
hills 14 1.4 0.4
lane -0.93
run 4 0.3
rock 0.83 0.5
rock 1.76 0.6
run 3 0.3
lane 0.93
run 3.5 0.3
rock -0.93 0.55
rock -1.85 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 12 3 -60
w 3.7
run 4 0.2
run 3 0.2
pow slow 1
w 2.0
run 7 0.5
w 3.7
run 3 0.2
bend 60 5.5 0.6
bend -60 5.5 0.6
surf ice
run 6 0.5
surf grass
run 3 0.2
lane 1.0
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
run 3 0.2
pow time 1
pipe 12 1.5 1.5
run 3 0.2
w 2.0
run 11 0.5
w 3.7
run 3 0.2
stream 6 0.8
run 3 0.2
surf ice
run 8 0.5
surf grass
run 3 0.2
lane -0.93
run 4 0.3
rock 0.83 0.5
rock 1.76 0.6
run 3 0.3
lane 0.93
run 3.5 0.3
rock -0.93 0.55
rock -1.85 0.5
run 2.5 0.2
lane 0
run 2 0.2
pipe 8 1.4 1.2
run 3 0.2
w 2.0
run 7 0.5
w 3.7
run 3 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
run 6 0.5
run 5 2.5
run 4 0.2
w 2.4
run 3 0.4
bend -40 8.1 0.7
w 3.7
run 3 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
run 5 2.5
run 4 0.2
run 3 0.2
river 4 1
run 3 0.2
lane -1.0
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
bend 80 8.1 0.6
check
bend -40 5.5 0.6
bend 40 5.5 0.6
hills 12 1.4 0.51
w 3.4
run 3 0.2
tube 12 4 -90
w 3.7
run 4 0.2
w 2.0
run 13 0.5
w 3.7
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 90
w 3.7
run 4 0.2
w 2.0
run 13 0.5
w 3.7
run 3 0.2
check
hills 12 1.6 0.37
bend 40 5.5 0.6
bend -40 5.5 0.6
run 5 2.5
run 4 0.2
surf ice
run 8 0.5
surf grass
run 3 0.2
pipe 10 1.3 1.2
run 3 0.2
bend 40 6.5 0.9
run 3 0.2
river 3 1
run 3 0.2
w 2.0
run 13 0.5
w 3.7
run 3 0.2
bend -60 5.5 0.6
bend 60 5.5 0.6
check
w 2.0
run 13 0.5
w 3.7
run 3 0.2
bend -40 5.5 0.6
bend 40 5.5 0.6
w 2.0
run 13 0.5
w 3.7
run 3 0.2
bend -60 5.5 0.6
bend 60 5.5 0.6
w 3.4
run 3 0.2
tube 10 4 -60
w 3.7
run 4 0.2
lane -0.93
run 4 0.3
rock 0.83 0.5
rock 1.76 0.6
run 3 0.3
lane 0.93
run 3.5 0.3
rock -0.93 0.55
rock -1.85 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 70 7.5 0.7
check
w 2.4
run 3 0.4
bend -50 6.7 0.7
w 3.7
run 3 0.2
w 2.0
run 9 0.5
w 3.7
run 3 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
hills 16 1.1 0.32
w 4.7
run 3 0.2
goal
level Black Sand|lava|185
w 3.7
run 5 0.3
hills 12 1.0 0.53
w 3.4
run 3 0.2
tube 12 3 90
w 3.7
run 4 0.2
run 3 0.2
pow shield -1
run 5 2.5
run 4 0.2
hills 16 1.2 0.41
bend -60 6.4 0.9
w 2.0
run 11 0.5
w 3.7
run 3 0.2
run 6 0.7
run 3 0.2
pow time 1
bend -40 5.4 0.6
bend 40 5.4 0.6
check
w 2.0
run 11 0.5
w 3.7
run 3 0.2
lane -1.0
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 5 0.5
surf grass
run 3 0.2
hills 16 1.5 0.32
run 3 0.2
pow slow -1
bend -40 5.4 0.6
bend 40 5.4 0.6
lane 1.0
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
hills 12 1.4 0.4
w 2.4
run 3 0.4
bend 40 6.9 0.8
w 3.7
run 3 0.2
run 5 2.5
run 4 0.2
check
run 3 0.2
pow grip -1
bend -60 5.4 0.6
bend 60 5.4 0.6
lane 1.0
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
lane 0.93
run 4 0.3
rock -0.83 0.5
rock -1.76 0.6
run 3 0.3
lane -0.93
run 3.5 0.3
rock 0.93 0.55
rock 1.85 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 0.6
bend -50 5.4 0.6
bend 50 5.4 0.6
run 5 2.5
run 4 0.2
pipe 12 1.4 1.3
run 3 0.2
bend -50 5.4 0.6
bend 50 5.4 0.6
hills 14 1.6 0.45
check
bend -90 8.0 0.5
lane 1.0
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.0
run 7 0.5
w 3.7
run 3 0.2
w 2.4
run 3 0.4
bend 40 6.5 0.7
w 3.7
run 3 0.2
lane -1.0
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -40 5.4 0.6
bend 40 5.4 0.6
w 2.4
run 3 0.4
bend 40 6.6 0.6
w 3.7
run 3 0.2
bend -50 5.4 0.6
bend 50 5.4 0.6
run 6 0.6
lane 1.0
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 4.7
run 3 0.2
goal
level Cinder Path|lava|200
w 3.6
run 5 0.3
bend 60 5.3 0.6
bend -60 5.3 0.6
hills 12 1.0 0.37
run 3 0.2
pow slow -1
lane 0.97
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
bend 60 5.3 0.6
bend -60 5.3 0.6
run 7 0.4
w 2.0
run 9 0.5
w 3.6
run 3 0.2
run 3 0.2
pow grip 0
bend -40 5.3 0.6
bend 40 5.3 0.6
w 2.4
run 3 0.4
bend 50 6.5 0.7
w 3.6
run 3 0.2
check
run 5 2.5
run 4 0.2
run 5 0.7
bend -50 7.6 0.7
run 3 0.2
pow shield 1
hills 10 1.5 0.32
w 3.4
run 3 0.2
tube 14 4 60
w 3.6
run 4 0.2
w 2.0
run 7 0.5
w 3.6
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 -60
w 3.6
run 4 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
check
run 3 0.2
pow time -1
w 2.0
run 11 0.5
w 3.6
run 3 0.2
lane 0.9
run 4 0.3
rock -0.81 0.5
rock -1.71 0.6
run 3 0.3
lane -0.9
run 3.5 0.3
rock 0.9 0.55
rock 1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 40 5.3 0.6
bend -40 5.3 0.6
lane 0.9
run 4 0.3
rock -0.81 0.5
rock -1.71 0.6
run 3 0.3
lane -0.9
run 3.5 0.3
rock 0.9 0.55
rock 1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
hills 16 1.5 0.54
w 2.0
run 13 0.5
w 3.6
run 3 0.2
pipe 10 1.5 1.3
run 3 0.2
check
bend 90 6.3 1.0
run 5 2.5
run 4 0.2
lane 0.9
run 4 0.3
rock -0.81 0.5
rock -1.71 0.6
run 3 0.3
lane -0.9
run 3.5 0.3
rock 0.9 0.55
rock 1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 -60
w 3.6
run 4 0.2
hills 10 1.0 0.42
run 5 2.5
run 4 0.2
w 2.4
run 3 0.4
bend -30 6.3 1.0
w 3.6
run 3 0.2
hills 16 1.2 0.44
check
w 2.4
run 3 0.4
bend 30 7.4 0.9
w 3.6
run 3 0.2
run 5 2.5
run 4 0.2
w 2.4
run 3 0.4
bend 50 7.7 0.6
w 3.6
run 3 0.2
pipe 10 1.1 1.5
run 3 0.2
w 4.6
run 3 0.2
goal
level Ember Creek|lava|200
w 3.6
run 5 0.3
w 3.4
run 3 0.2
tube 14 3 90
w 3.6
run 4 0.2
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow slow 1
run 5 2.5
run 4 0.2
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.0
run 11 0.5
w 3.6
run 3 0.2
run 5 2.5
run 4 0.2
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time -1
w 3.4
run 3 0.2
tube 14 3 -120
w 3.6
run 4 0.2
check
bend 40 6.3 0.8
lane 0.97
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.0
run 13 0.5
w 3.6
run 3 0.2
bend -40 5.3 0.6
bend 40 5.3 0.6
run 3 0.2
pow shield -1
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 4 0.5
hills 16 1.4 0.34
run 8 0.6
pipe 10 1.1 1.5
run 3 0.2
run 3 0.2
pow grip 0
hills 12 1.3 0.52
check
w 2.0
run 9 0.5
w 3.6
run 3 0.2
bend 80 6.3 0.7
hills 12 1.5 0.38
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
lane -0.9
run 4 0.3
rock 0.81 0.5
rock 1.71 0.6
run 3 0.3
lane 0.9
run 3.5 0.3
rock -0.9 0.55
rock -1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
pipe 12 1.2 1.3
run 3 0.2
w 2.4
run 3 0.4
bend -50 7.8 0.8
w 3.6
run 3 0.2
bend -70 6.8 0.7
check
lane 0.9
run 4 0.3
rock -0.81 0.5
rock -1.71 0.6
run 3 0.3
lane -0.9
run 3.5 0.3
rock 0.9 0.55
rock 1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
bend 40 7.2 0.8
hills 16 1.0 0.53
surf slick
run 8 0.5
surf grass
run 3 0.2
pipe 10 1.4 1.5
run 3 0.2
run 5 2.5
run 4 0.2
w 2.4
run 3 0.4
bend -30 6.7 0.7
w 3.6
run 3 0.2
lane -0.97
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.0
run 13 0.5
w 3.6
run 3 0.2
lane -0.9
run 4 0.3
rock 0.81 0.5
rock 1.71 0.6
run 3 0.3
lane 0.9
run 3.5 0.3
rock -0.9 0.55
rock -1.8 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 4.6
run 3 0.2
goal
level The Forge|lava|190
w 3.5
run 5 0.3
lane 0.88
run 4 0.3
rock -0.79 0.5
rock -1.66 0.6
run 3 0.3
lane -0.88
run 3.5 0.3
rock 0.88 0.55
rock 1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 1.9
run 9 0.5
w 3.5
run 3 0.2
run 3 0.2
pow shield 1
run 5 2.5
run 4 0.2
w 1.9
run 13 0.5
w 3.5
run 3 0.2
w 2.3
run 3 0.4
bend 40 6.1 0.8
w 3.5
run 3 0.2
pipe 8 1.0 1.6
run 3 0.2
bend 40 5.9 0.8
run 3 0.2
pow time 0
lane -0.95
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
check
run 4 0.3
w 1.9
run 7 0.5
w 3.5
run 3 0.2
pipe 10 1.4 1.5
run 3 0.2
lane -0.95
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow grip 0
bend -60 5.2 0.6
bend 60 5.2 0.6
run 5 2.5
run 4 0.2
bend -50 5.2 0.6
bend 50 5.2 0.6
w 3.4
run 3 0.2
tube 10 3 -60
w 3.5
run 4 0.2
run 5 0.5
run 3 0.2
pow slow -1
w 2.3
run 3 0.4
bend 30 7.7 0.5
w 3.5
run 3 0.2
check
w 1.9
run 11 0.5
w 3.5
run 3 0.2
w 2.3
run 3 0.4
bend -40 7.6 0.7
w 3.5
run 3 0.2
lane -0.88
run 4 0.3
rock 0.79 0.5
rock 1.66 0.6
run 3 0.3
lane 0.88
run 3.5 0.3
rock -0.88 0.55
rock -1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane -0.95
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
w 3.4
run 3 0.2
tube 10 3 -60
w 3.5
run 4 0.2
bend 90 6.4 1.0
run 7 0.6
check
hills 16 1.4 0.53
lane 0.95
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
pipe 8 1.4 1.5
run 3 0.2
bend -50 6.2 0.6
lane 0.95
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend 30 6.8 0.5
bend -60 5.2 0.6
bend 60 5.2 0.6
lane 0.95
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 3 0.4
bend -40 7.1 0.8
w 3.5
run 3 0.2
hills 12 1.5 0.47
surf slick
run 8 0.5
surf grass
run 3 0.2
hills 16 1.5 0.38
w 4.5
run 3 0.2
goal
level Caldera|lava|195
w 3.5
run 5 0.3
w 1.9
run 11 0.5
w 3.5
run 3 0.2
w 2.3
run 3 0.4
bend 30 6.1 0.7
w 3.5
run 3 0.2
run 3 0.2
pow grip 1
bend -40 6.6 0.6
w 2.3
run 3 0.4
bend -30 6.0 0.6
w 3.5
run 3 0.2
run 5 2.5
run 4 0.2
w 1.9
run 13 0.5
w 3.5
run 3 0.2
run 4 0.4
run 3 0.2
pow slow 1
lane 0.88
run 4 0.3
rock -0.79 0.5
rock -1.66 0.6
run 3 0.3
lane -0.88
run 3.5 0.3
rock 0.88 0.55
rock 1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 80 6.3 0.8
check
lane 0.95
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend -30 7.5 0.8
w 2.3
run 3 0.4
bend 40 6.8 0.5
w 3.5
run 3 0.2
run 3 0.2
pow shield 0
run 5 2.5
run 4 0.2
pipe 10 1.3 1.6
run 3 0.2
bend -50 5.1 0.6
bend 50 5.1 0.6
bend -70 7.5 0.8
w 1.9
run 9 0.5
w 3.5
run 3 0.2
run 3 0.2
pow time 0
w 2.3
run 3 0.4
bend -30 6.3 0.8
w 3.5
run 3 0.2
surf slick
run 8 0.5
surf grass
run 3 0.2
check
lane 0.88
run 4 0.3
rock -0.79 0.5
rock -1.66 0.6
run 3 0.3
lane -0.88
run 3.5 0.3
rock 0.88 0.55
rock 1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 3.4
run 3 0.2
tube 12 3 60
w 3.5
run 4 0.2
run 5 2.5
run 4 0.2
lane 0.88
run 4 0.3
rock -0.79 0.5
rock -1.66 0.6
run 3 0.3
lane -0.88
run 3.5 0.3
rock 0.88 0.55
rock 1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 3 0.4
bend -30 6.2 0.6
w 3.5
run 3 0.2
surf slick
run 6 0.5
surf grass
run 3 0.2
w 1.9
run 7 0.5
w 3.5
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 90
w 3.5
run 4 0.2
check
surf slick
run 8 0.5
surf grass
run 3 0.2
run 4 0.3
lane -0.88
run 4 0.3
rock 0.79 0.5
rock 1.66 0.6
run 3 0.3
lane 0.88
run 3.5 0.3
rock -0.88 0.55
rock -1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -50 5.1 0.6
bend 50 5.1 0.6
lane 0.95
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
hills 12 1.2 0.3
surf slick
run 5 0.5
surf grass
run 3 0.2
w 1.9
run 13 0.5
w 3.5
run 3 0.2
w 2.3
run 3 0.4
bend -30 7.3 0.7
w 3.5
run 3 0.2
check
lane -0.88
run 4 0.3
rock 0.79 0.5
rock 1.66 0.6
run 3 0.3
lane 0.88
run 3.5 0.3
rock -0.88 0.55
rock -1.75 0.5
run 2.5 0.2
lane 0
run 2 0.2
lane -0.95
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
bend -50 5.1 0.6
bend 50 5.1 0.6
w 4.5
run 3 0.2
goal
level Final Descent|lava|305
w 3.4
run 5 0.3
run 5 2.5
run 4 0.2
bend 50 5.0 0.6
bend -50 5.0 0.6
run 3 0.2
pow grip 0
surf slick
run 5 0.5
surf grass
run 3 0.2
bend 50 5.0 0.6
bend -50 5.0 0.6
w 1.9
run 13 0.5
w 3.4
run 3 0.2
bend -60 6.1 0.5
w 2.3
run 3 0.4
bend 40 6.3 0.9
w 3.4
run 3 0.2
run 3 0.2
pow shield -1
lane -0.92
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 2.3
run 3 0.4
bend 50 6.3 0.9
w 3.4
run 3 0.2
check
w 1.9
run 7 0.5
w 3.4
run 3 0.2
lane -0.92
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
pipe 8 1.3 1.3
run 3 0.2
run 3 0.2
pow slow -1
w 1.9
run 9 0.5
w 3.4
run 3 0.2
bend -40 5.8 0.5
w 1.9
run 9 0.5
w 3.4
run 3 0.2
run 5 2.5
run 4 0.2
lane -0.85
run 4 0.3
rock 0.77 0.5
rock 1.61 0.6
run 3 0.3
lane 0.85
run 3.5 0.3
rock -0.85 0.55
rock -1.7 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 3 0.2
pow time -1
run 7 0.6
check
lane -0.85
run 4 0.3
rock 0.77 0.5
rock 1.61 0.6
run 3 0.3
lane 0.85
run 3.5 0.3
rock -0.85 0.55
rock -1.7 0.5
run 2.5 0.2
lane 0
run 2 0.2
w 1.9
run 13 0.5
w 3.4
run 3 0.2
surf slick
run 5 0.5
surf grass
run 3 0.2
w 1.9
run 7 0.5
w 3.4
run 3 0.2
run 5 2.5
run 4 0.2
w 1.9
run 7 0.5
w 3.4
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 60
w 3.4
run 4 0.2
lane 0.92
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
check
run 5 2.5
run 4 0.2
bend -70 6.3 0.7
run 5 2.5
run 4 0.2
w 1.9
run 13 0.5
w 3.4
run 3 0.2
lane 0.92
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
run 5 2.5
run 4 0.2
pipe 8 1.4 1.2
run 3 0.2
w 1.9
run 7 0.5
w 3.4
run 3 0.2
w 2.3
run 3 0.4
bend -50 5.8 0.7
w 3.4
run 3 0.2
pipe 12 1.3 1.4
run 3 0.2
check
run 6 0.3
w 2.3
run 3 0.4
bend 50 6.3 0.8
w 3.4
run 3 0.2
bend 40 5.0 0.6
bend -40 5.0 0.6
surf slick
run 5 0.5
surf grass
run 3 0.2
hills 12 1.5 0.48
bend 60 6.5 0.7
surf slick
run 5 0.5
surf grass
run 3 0.2
bend -40 5.0 0.6
bend 40 5.0 0.6
lane 0.92
run 4 0.3
log -1
run 2.5 0.2
lane 0
run 2 0.2
bend -60 5.0 0.6
bend 60 5.0 0.6
surf slick
run 6 0.5
surf grass
run 3 0.2
w 1.9
run 11 0.5
w 3.4
run 3 0.2
check
bend 40 6.1 0.8
run 8 0.3
run 5 2.5
run 4 0.2
hills 10 1.1 0.47
lane 0.85
run 4 0.3
rock -0.77 0.5
rock -1.61 0.6
run 3 0.3
lane -0.85
run 3.5 0.3
rock 0.85 0.55
rock 1.7 0.5
run 2.5 0.2
lane 0
run 2 0.2
run 5 0.4
w 1.9
run 7 0.5
w 3.4
run 3 0.2
lane -0.85
run 4 0.3
rock 0.77 0.5
rock 1.61 0.6
run 3 0.3
lane 0.85
run 3.5 0.3
rock -0.85 0.55
rock -1.7 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend -40 7.1 0.6
w 1.9
run 13 0.5
w 3.4
run 3 0.2
check
run 6 0.6
hills 10 1.4 0.38
w 2.3
run 3 0.4
bend -30 6.0 0.9
w 3.4
run 3 0.2
hills 12 1.1 0.55
lane -0.85
run 4 0.3
rock 0.77 0.5
rock 1.61 0.6
run 3 0.3
lane 0.85
run 3.5 0.3
rock -0.85 0.55
rock -1.7 0.5
run 2.5 0.2
lane 0
run 2 0.2
bend 70 5.9 0.6
pipe 12 1.3 1.2
run 3 0.2
bend -60 5.0 0.6
bend 60 5.0 0.6
run 5 2.5
run 4 0.2
lane -0.92
run 4 0.3
log 1
run 2.5 0.2
lane 0
run 2 0.2
w 4.4
run 3 0.2
goal
"""
