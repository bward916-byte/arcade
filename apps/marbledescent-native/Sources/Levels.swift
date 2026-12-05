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
level Rolling Hills|meadow|65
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
run 3 0.2
pow grip 1
bend -40 7.8 0.6
bend 40 7.8 0.6
w 2.7
run 7 0.5
w 5.3
run 3 0.2
w 6
run 3 0.2
goal
level Clover Run|meadow|80
w 5.2
run 5 0.3
bend 60 7.7 0.6
bend -60 7.7 0.6
bend 60 10.1 0.8
run 3 0.2
pow shield -1
w 2.6
run 9 0.5
w 5.2
run 3 0.2
stream 10 1.0
run 3 0.2
w 2.6
run 13 0.5
w 5.2
run 3 0.2
run 3 0.2
pow slow 0
pipe 12 1.3 1.6
run 3 0.2
hills 16 1.2 0.47
w 6
run 3 0.2
goal
level Brook Crossing|meadow|70
w 5.2
run 5 0.3
hills 16 1.2 0.47
pipe 10 1.2 1.3
run 3 0.2
run 3 0.2
pow slow -1
w 2.6
run 11 0.5
w 5.2
run 3 0.2
bend -30 11.2 0.7
stream 8 1.0
run 3 0.2
check
run 3 0.2
pow shield -1
pipe 8 1.2 1.4
run 3 0.2
stream 6 1.0
run 3 0.2
pipe 10 1.5 1.3
run 3 0.2
w 6
run 3 0.2
goal
level Cascade Falls|meadow|130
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
bend 30 10.9 0.7
run 8 0.6
run 3 0.2
pow shield -1
stream 8 1.1
run 3 0.2
check
hills 10 1.4 0.31
stream 6 1.1
run 3 0.2
run 3 0.2
pow time -1
bend 30 9.4 0.7
bend -50 7.6 0.6
bend 50 7.6 0.6
run 5 2.5
run 4 0.2
run 3 0.2
pow grip 0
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
run 3 0.2
river 4 1
run 3 0.2
bend -60 7.6 0.6
bend 60 7.6 0.6
hills 14 1.1 0.34
run 5 2.5
run 4 0.2
w 6
run 3 0.2
goal
level Pine Trail|forest|80
w 5.1
run 5 0.3
bend -50 9.3 1.0
w 2.6
run 11 0.5
w 5.1
run 3 0.2
run 3 0.2
pow shield 1
pipe 10 1.2 1.3
run 3 0.2
stream 6 1.1
run 3 0.2
pipe 8 1.2 1.5
run 3 0.2
check
run 3 0.2
pow slow 0
w 2.6
run 13 0.5
w 5.1
run 3 0.2
bend 60 7.5 0.6
bend -60 7.5 0.6
bend 50 10.5 0.8
w 6
run 3 0.2
goal
level Mossy Hollow|forest|80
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
w 2.5
run 11 0.5
w 5.0
run 3 0.2
run 3 0.2
river 3 -1
run 3 0.2
bend 40 9.3 0.7
check
run 3 0.2
pow grip 1
hills 14 1.4 0.54
w 2.5
run 7 0.5
w 5.0
run 3 0.2
hills 10 1.1 0.3
run 3 0.2
pow slow -1
bend -40 9.9 0.7
w 6
run 3 0.2
goal
level Fern Gully|forest|85
w 4.9
run 5 0.3
w 2.5
run 13 0.5
w 4.9
run 3 0.2
hills 14 1.0 0.33
run 3 0.2
pow time -1
w 3.4
run 3 0.2
tube 10 4 60
w 4.9
run 4 0.2
bend -40 7.3 0.6
bend 40 7.3 0.6
check
run 8 0.6
run 3 0.2
pow grip 1
hills 16 1.4 0.54
w 2.5
run 11 0.5
w 4.9
run 3 0.2
w 2.9
run 3 0.4
bend -30 9.3 0.7
w 4.9
run 3 0.2
run 3 0.2
pow slow -1
w 2.5
run 11 0.5
w 4.9
run 3 0.2
w 5.9
run 3 0.2
goal
level Timber Chute|forest|75
w 4.9
run 5 0.3
run 5 2.5
run 4 0.2
bend 60 10.4 0.6
run 3 0.2
pow time 0
w 2.5
run 13 0.5
w 4.9
run 3 0.2
bend -30 9.2 0.8
stream 6 0.9
run 3 0.2
run 3 0.2
pow slow 0
run 5 2.5
run 4 0.2
check
w 3.4
run 3 0.2
tube 14 4 -90
w 4.9
run 4 0.2
w 2.9
run 3 0.4
bend 30 10.5 0.9
w 4.9
run 3 0.2
run 3 0.2
pow grip 0
bend -60 10.4 0.9
w 5.9
run 3 0.2
goal
level Creekside|forest|80
w 4.8
run 5 0.3
w 3.4
run 3 0.2
tube 14 3 60
w 4.8
run 4 0.2
bend -60 7.1 0.6
bend 60 7.1 0.6
run 3 0.2
pow grip 0
bend -30 10.1 0.8
run 6 0.3
w 2.9
run 3 0.4
bend -30 9.4 0.8
w 4.8
run 3 0.2
check
run 3 0.2
pow time 1
run 5 2.5
run 4 0.2
bend -30 9.4 0.7
bend 40 7.1 0.6
bend -40 7.1 0.6
run 3 0.2
pow slow 0
run 3 0.2
river 4 1
run 3 0.2
pipe 12 1.5 1.4
run 3 0.2
w 5.8
run 3 0.2
goal
level Old Growth|forest|155
w 4.8
run 5 0.3
run 5 2.5
run 4 0.2
w 2.4
run 11 0.5
w 4.8
run 3 0.2
run 3 0.2
pow time -1
bend 40 7.1 0.6
bend -40 7.1 0.6
run 6 0.3
w 3.4
run 3 0.2
tube 10 4 60
w 4.8
run 4 0.2
run 3 0.2
pow grip -1
run 5 2.5
run 4 0.2
check
hills 12 1.3 0.35
w 2.4
run 11 0.5
w 4.8
run 3 0.2
run 3 0.2
pow shield 1
hills 12 1.4 0.46
w 2.4
run 11 0.5
w 4.8
run 3 0.2
w 3.4
run 3 0.2
tube 10 4 -90
w 4.8
run 4 0.2
check
run 3 0.2
pow slow -1
stream 8 1.1
run 3 0.2
w 2.4
run 13 0.5
w 4.8
run 3 0.2
run 5 2.5
run 4 0.2
bend 40 10.0 0.8
w 2.4
run 13 0.5
w 4.8
run 3 0.2
run 5 2.5
run 4 0.2
check
run 3 0.2
river 5 -1
run 3 0.2
w 3.4
run 3 0.2
tube 10 3 -60
w 4.8
run 4 0.2
bend -40 9.9 1.0
w 3.4
run 3 0.2
tube 10 3 60
w 4.8
run 4 0.2
bend 30 10.4 0.9
bend -50 7.1 0.6
bend 50 7.1 0.6
w 2.8
run 3 0.4
bend 50 10.3 0.6
w 4.8
run 3 0.2
w 5.8
run 3 0.2
goal
level Dusty Ridge|desert|85
w 4.7
run 5 0.3
pipe 8 1.5 1.3
run 3 0.2
w 2.4
run 13 0.5
w 4.7
run 3 0.2
run 3 0.2
pow shield 0
hills 16 1.2 0.53
bend 40 10.0 0.7
run 8 0.5
check
run 3 0.2
pow grip 1
bend 40 9.7 0.7
w 3.4
run 3 0.2
tube 14 4 -60
w 4.7
run 4 0.2
w 2.4
run 11 0.5
w 4.7
run 3 0.2
run 3 0.2
pow time 0
bend -70 10.4 0.8
w 2.8
run 3 0.4
bend 30 8.9 0.7
w 4.7
run 3 0.2
w 5.7
run 3 0.2
goal
level Red Rock|desert|105
w 4.7
run 5 0.3
bend 60 6.9 0.6
bend -60 6.9 0.6
w 2.4
run 13 0.5
w 4.7
run 3 0.2
run 3 0.2
pow shield -1
bend 60 6.9 0.6
bend -60 6.9 0.6
hills 16 1.6 0.44
check
w 2.4
run 13 0.5
w 4.7
run 3 0.2
run 3 0.2
pow grip 0
bend 30 8.8 0.7
w 2.4
run 11 0.5
w 4.7
run 3 0.2
w 2.8
run 3 0.4
bend 50 9.7 0.8
w 4.7
run 3 0.2
run 3 0.2
pow time 0
pipe 12 1.2 1.5
run 3 0.2
w 2.4
run 11 0.5
w 4.7
run 3 0.2
hills 14 1.6 0.41
w 5.7
run 3 0.2
goal
level Dry Wash|desert|100
w 4.6
run 5 0.3
pipe 8 1.5 1.3
run 3 0.2
w 2.4
run 7 0.5
w 4.6
run 3 0.2
run 3 0.2
pow time 1
hills 16 1.1 0.31
w 2.4
run 13 0.5
w 4.6
run 3 0.2
w 2.8
run 3 0.4
bend -40 9.9 0.8
w 4.6
run 3 0.2
check
run 3 0.2
pow shield -1
w 2.4
run 13 0.5
w 4.6
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 90
w 4.6
run 4 0.2
run 5 2.5
run 4 0.2
run 3 0.2
pow slow 0
bend -60 9.8 1.0
w 2.8
run 3 0.4
bend 50 9.6 0.8
w 4.6
run 3 0.2
w 2.4
run 7 0.5
w 4.6
run 3 0.2
w 5.6
run 3 0.2
goal
level Slot Canyon|desert|90
w 4.5
run 5 0.3
w 2.4
run 13 0.5
w 4.5
run 3 0.2
bend -50 6.7 0.6
bend 50 6.7 0.6
run 3 0.2
pow grip 0
w 2.4
run 7 0.5
w 4.5
run 3 0.2
bend 60 9.3 0.6
hills 12 1.1 0.34
check
run 3 0.2
pow slow 0
run 5 2.5
run 4 0.2
bend -30 8.6 0.5
bend 50 6.7 0.6
bend -50 6.7 0.6
run 3 0.2
pow shield -1
w 3.4
run 3 0.2
tube 12 4 -120
w 4.5
run 4 0.2
bend 50 9.1 0.5
hills 16 1.6 0.48
w 5.5
run 3 0.2
goal
level Mesa Drop|desert|100
w 4.5
run 5 0.3
bend -40 6.6 0.6
bend 40 6.6 0.6
w 2.3
run 13 0.5
w 4.5
run 3 0.2
run 3 0.2
pow time 0
bend 70 9.4 1.0
w 3.4
run 3 0.2
tube 12 4 -120
w 4.5
run 4 0.2
w 2.3
run 9 0.5
w 4.5
run 3 0.2
check
run 3 0.2
pow shield -1
hills 10 1.5 0.44
bend 50 6.6 0.6
bend -50 6.6 0.6
hills 14 1.4 0.55
run 3 0.2
pow slow 0
bend 40 6.6 0.6
bend -40 6.6 0.6
w 3.4
run 3 0.2
tube 14 4 60
w 4.5
run 4 0.2
w 2.3
run 13 0.5
w 4.5
run 3 0.2
run 3 0.2
pow grip -1
bend 70 9.3 0.6
w 5.5
run 3 0.2
goal
level Cactus Flats|desert|185
w 4.4
run 5 0.3
hills 12 1.4 0.39
w 2.3
run 9 0.5
w 4.4
run 3 0.2
run 3 0.2
pow shield 0
pipe 8 1.5 1.5
run 3 0.2
w 2.3
run 11 0.5
w 4.4
run 3 0.2
bend -60 7.8 0.5
run 3 0.2
pow slow 0
bend 50 6.5 0.6
bend -50 6.5 0.6
check
bend 60 8.6 0.7
w 2.3
run 9 0.5
w 4.4
run 3 0.2
run 3 0.2
pow grip 0
hills 16 1.6 0.5
bend -60 8.5 1.0
pipe 10 1.4 1.5
run 3 0.2
run 3 0.2
pow time -1
w 2.6999999999999997
run 3 0.4
bend 40 8.2 0.9
w 4.4
run 3 0.2
check
bend -30 9.1 0.7
pipe 10 1.1 1.4
run 3 0.2
run 7 0.5
hills 10 1.0 0.54
w 2.3
run 7 0.5
w 4.4
run 3 0.2
bend 50 6.5 0.6
bend -50 6.5 0.6
w 2.6999999999999997
run 3 0.4
bend -40 8.8 0.9
w 4.4
run 3 0.2
check
w 2.3
run 11 0.5
w 4.4
run 3 0.2
hills 14 1.3 0.35
bend 50 6.5 0.6
bend -50 6.5 0.6
run 5 2.5
run 4 0.2
w 2.6999999999999997
run 3 0.4
bend 40 8.9 0.8
w 4.4
run 3 0.2
run 5 2.5
run 4 0.2
check
hills 16 1.2 0.41
w 3.4
run 3 0.2
tube 14 4 60
w 4.4
run 4 0.2
bend -70 9.5 0.9
w 5.4
run 3 0.2
goal
level Boardwalk|coast|105
w 4.4
run 5 0.3
bend 70 8.7 0.6
w 2.3
run 9 0.5
w 4.4
run 3 0.2
run 3 0.2
pow grip -1
hills 16 1.1 0.41
run 5 2.5
run 4 0.2
w 2.3
run 11 0.5
w 4.4
run 3 0.2
check
run 3 0.2
pow time 0
pipe 12 1.4 1.4
run 3 0.2
run 3 0.2
river 4 -1
run 3 0.2
w 2.3
run 9 0.5
w 4.4
run 3 0.2
run 3 0.2
pow slow 0
bend -50 6.5 0.6
bend 50 6.5 0.6
hills 16 1.6 0.33
w 2.6999999999999997
run 3 0.4
bend -30 8.2 1.0
w 4.4
run 3 0.2
run 3 0.2
pow shield 0
w 2.3
run 13 0.5
w 4.4
run 3 0.2
w 5.4
run 3 0.2
goal
level Tide Pools|coast|85
w 4.3
run 5 0.3
stream 8 0.8
run 3 0.2
run 7 0.5
run 3 0.2
pow grip 0
w 2.3
run 11 0.5
w 4.3
run 3 0.2
pipe 12 1.5 1.4
run 3 0.2
w 2.6999999999999997
run 3 0.4
bend 30 8.5 0.8
w 4.3
run 3 0.2
run 3 0.2
pow shield 0
stream 10 1.1
run 3 0.2
check
run 3 0.2
river 5 -1
run 3 0.2
w 2.3
run 11 0.5
w 4.3
run 3 0.2
run 3 0.2
pow time 1
stream 8 0.9
run 3 0.2
bend -60 8.7 0.7
w 2.3
run 9 0.5
w 4.3
run 3 0.2
run 3 0.2
pow slow -1
run 3 0.2
river 4 -1
run 3 0.2
w 5.3
run 3 0.2
goal
level Driftwood|coast|100
w 4.3
run 5 0.3
w 2.2
run 9 0.5
w 4.3
run 3 0.2
w 3.4
run 3 0.2
tube 10 4 60
w 4.3
run 4 0.2
run 3 0.2
pow slow 0
w 2.2
run 11 0.5
w 4.3
run 3 0.2
hills 10 1.3 0.42
w 2.2
run 9 0.5
w 4.3
run 3 0.2
check
run 3 0.2
pow shield -1
bend -60 6.3 0.6
bend 60 6.3 0.6
w 3.4
run 3 0.2
tube 14 4 -120
w 4.3
run 4 0.2
w 2.2
run 9 0.5
w 4.3
run 3 0.2
run 3 0.2
pow grip 0
w 3.4
run 3 0.2
tube 12 4 60
w 4.3
run 4 0.2
check
run 5 2.5
run 4 0.2
run 3 0.2
river 3 -1
run 3 0.2
run 3 0.2
pow time 0
w 2.2
run 11 0.5
w 4.3
run 3 0.2
run 3 0.2
river 3 -1
run 3 0.2
w 5.3
run 3 0.2
goal
level Sea Cliff|coast|95
w 4.2
run 5 0.3
run 7 0.4
w 2.2
run 9 0.5
w 4.2
run 3 0.2
run 3 0.2
pow grip 0
bend 60 6.2 0.6
bend -60 6.2 0.6
w 2.2
run 9 0.5
w 4.2
run 3 0.2
run 3 0.2
river 3 -1
run 3 0.2
run 3 0.2
pow time -1
bend -50 9.2 0.8
check
run 6 0.6
bend 60 6.2 0.6
bend -60 6.2 0.6
run 3 0.2
pow shield -1
w 2.2
run 11 0.5
w 4.2
run 3 0.2
run 5 2.5
run 4 0.2
w 2.6
run 3 0.4
bend -30 9.2 0.8
w 4.2
run 3 0.2
run 3 0.2
pow slow 0
bend 50 6.2 0.6
bend -50 6.2 0.6
run 3 0.2
river 5 1
run 3 0.2
w 5.2
run 3 0.2
goal
level Lighthouse Run|coast|95
w 4.1
run 5 0.3
w 2.2
run 7 0.5
w 4.1
run 3 0.2
pipe 8 1.3 1.3
run 3 0.2
run 3 0.2
pow grip 0
stream 10 0.9
run 3 0.2
w 2.2
run 13 0.5
w 4.1
run 3 0.2
bend 30 8.1 0.6
run 3 0.2
pow slow 0
stream 8 0.9
run 3 0.2
check
bend 50 8.9 0.5
w 2.2
run 9 0.5
w 4.1
run 3 0.2
run 3 0.2
pow time -1
pipe 12 1.3 1.4
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 -90
w 4.1
run 4 0.2
bend 60 6.1 0.6
bend -60 6.1 0.6
run 3 0.2
pow shield 0
run 3 0.2
river 3 -1
run 3 0.2
w 2.2
run 7 0.5
w 4.1
run 3 0.2
w 5.1
run 3 0.2
goal
level Breakwater|coast|185
w 4.1
run 5 0.3
run 3 0.2
river 3 -1
run 3 0.2
w 2.2
run 11 0.5
w 4.1
run 3 0.2
run 3 0.2
pow time 0
run 3 0.2
river 4 1
run 3 0.2
w 2.2
run 11 0.5
w 4.1
run 3 0.2
w 2.6
run 3 0.4
bend 50 8.0 0.6
w 4.1
run 3 0.2
run 3 0.2
pow slow 0
pipe 12 1.6 1.4
run 3 0.2
check
w 2.6
run 3 0.4
bend -30 8.0 1.0
w 4.1
run 3 0.2
bend 40 6.0 0.6
bend -40 6.0 0.6
run 3 0.2
pow shield -1
w 3.4
run 3 0.2
tube 10 4 -90
w 4.1
run 4 0.2
run 3 0.2
river 3 -1
run 3 0.2
w 2.2
run 13 0.5
w 4.1
run 3 0.2
run 3 0.2
pow grip 1
bend 30 7.5 0.9
check
w 2.2
run 13 0.5
w 4.1
run 3 0.2
run 3 0.2
river 3 1
run 3 0.2
pipe 12 1.5 1.6
run 3 0.2
run 3 0.2
river 3 1
run 3 0.2
w 2.2
run 9 0.5
w 4.1
run 3 0.2
bend -50 7.2 0.6
w 2.2
run 7 0.5
w 4.1
run 3 0.2
check
stream 10 1.0
run 3 0.2
hills 12 1.1 0.42
w 2.2
run 13 0.5
w 4.1
run 3 0.2
bend 60 6.0 0.6
bend -60 6.0 0.6
stream 8 1.0
run 3 0.2
bend 50 6.0 0.6
bend -50 6.0 0.6
check
run 3 0.2
river 3 -1
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 120
w 4.1
run 4 0.2
w 2.2
run 7 0.5
w 4.1
run 3 0.2
w 3.4
run 3 0.2
tube 10 3 -90
w 4.1
run 4 0.2
bend 70 8.4 0.6
run 5 2.5
run 4 0.2
pipe 10 1.1 1.3
run 3 0.2
w 5.1
run 3 0.2
goal
level First Snow|ice|85
w 4.0
run 5 0.3
run 7 0.5
pipe 8 1.1 1.3
run 3 0.2
run 3 0.2
pow shield -1
stream 8 1.2
run 3 0.2
hills 12 1.1 0.49
run 5 2.5
run 4 0.2
run 3 0.2
pow slow 1
w 2.6
run 3 0.4
bend -40 7.5 0.6
w 4.0
run 3 0.2
check
stream 8 0.8
run 3 0.2
run 4 0.5
run 3 0.2
pow grip 1
hills 14 1.5 0.5
run 3 0.2
river 5 1
run 3 0.2
run 5 0.6
run 3 0.2
pow time 1
run 3 0.2
river 5 -1
run 3 0.2
pipe 10 1.1 1.6
run 3 0.2
run 6 0.6
w 5.0
run 3 0.2
goal
level Frozen Creek|ice|90
w 4.0
run 5 0.3
run 4 0.5
bend -30 7.9 0.8
run 3 0.2
pow slow 1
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
bend -40 5.9 0.6
bend 40 5.9 0.6
w 2.1
run 7 0.5
w 4.0
run 3 0.2
w 2.5
run 3 0.4
bend -50 8.5 0.8
w 4.0
run 3 0.2
check
run 3 0.2
pow shield -1
hills 10 1.6 0.54
bend 50 5.9 0.6
bend -50 5.9 0.6
run 5 2.5
run 4 0.2
run 3 0.2
pow time 1
surf ice
run 8 0.5
surf grass
run 3 0.2
bend 60 5.9 0.6
bend -60 5.9 0.6
w 2.5
run 3 0.4
bend 30 7.9 1.0
w 4.0
run 3 0.2
w 5.0
run 3 0.2
goal
level Thin Ice|ice|100
w 3.9
run 5 0.3
w 2.5
run 3 0.4
bend 50 8.2 0.8
w 3.9
run 3 0.2
bend -60 5.8 0.6
bend 60 5.8 0.6
run 3 0.2
pow time 1
run 3 0.2
river 5 1
run 3 0.2
surf ice
run 6 0.5
surf grass
run 3 0.2
bend -50 5.8 0.6
bend 50 5.8 0.6
run 3 0.2
pow shield 0
run 4 0.4
run 3 0.2
river 4 1
run 3 0.2
check
w 2.1
run 13 0.5
w 3.9
run 3 0.2
run 3 0.2
pow slow 0
w 2.5
run 3 0.4
bend -50 7.9 0.7
w 3.9
run 3 0.2
bend -60 6.7 0.5
w 2.5
run 3 0.4
bend 50 7.7 0.8
w 3.9
run 3 0.2
run 3 0.2
pow grip 1
bend 50 5.8 0.6
bend -50 5.8 0.6
hills 10 1.3 0.43
bend -40 5.8 0.6
bend 40 5.8 0.6
w 2.5
run 3 0.4
bend 40 8.6 0.8
w 3.9
run 3 0.2
w 4.9
run 3 0.2
goal
level Glacier Run|ice|100
w 3.9
run 5 0.3
bend 50 5.7 0.6
bend -50 5.7 0.6
run 3 0.2
river 5 -1
run 3 0.2
run 3 0.2
pow slow -1
w 2.1
run 7 0.5
w 3.9
run 3 0.2
run 3 0.2
river 5 1
run 3 0.2
w 2.1
run 9 0.5
w 3.9
run 3 0.2
run 3 0.2
pow shield -1
w 2.5
run 3 0.4
bend -40 8.5 0.9
w 3.9
run 3 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
bend 50 5.7 0.6
bend -50 5.7 0.6
run 3 0.2
pow time -1
bend 90 7.9 0.8
w 3.4
run 3 0.2
tube 12 4 -90
w 3.9
run 4 0.2
bend 90 7.8 0.9
run 3 0.2
pow grip 1
hills 12 1.1 0.36
check
surf ice
run 8 0.5
surf grass
run 3 0.2
bend -50 5.7 0.6
bend 50 5.7 0.6
surf ice
run 5 0.5
surf grass
run 3 0.2
w 4.9
run 3 0.2
goal
level White Pass|ice|90
w 3.8
run 5 0.3
w 2.1
run 7 0.5
w 3.8
run 3 0.2
bend -60 6.9 0.9
run 3 0.2
pow slow -1
run 3 0.2
river 4 -1
run 3 0.2
w 2.5
run 3 0.4
bend 30 7.9 0.6
w 3.8
run 3 0.2
bend 40 5.6 0.6
bend -40 5.6 0.6
run 3 0.2
pow shield -1
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
river 4 -1
run 3 0.2
check
bend 80 7.0 0.6
run 3 0.2
pow grip 0
w 2.1
run 9 0.5
w 3.8
run 3 0.2
bend -50 5.6 0.6
bend 50 5.6 0.6
w 2.1
run 7 0.5
w 3.8
run 3 0.2
run 3 0.2
pow time 0
w 2.5
run 3 0.4
bend -40 7.0 0.8
w 3.8
run 3 0.2
w 2.1
run 13 0.5
w 3.8
run 3 0.2
bend 40 8.3 0.6
bend -40 5.6 0.6
bend 40 5.6 0.6
w 4.8
run 3 0.2
goal
level Summit Drop|ice|190
w 3.7
run 5 0.3
bend -70 6.9 0.8
w 2.0
run 11 0.5
w 3.7
run 3 0.2
run 3 0.2
pow slow 0
stream 8 0.8
run 3 0.2
w 2.0
run 11 0.5
w 3.7
run 3 0.2
run 8 0.4
run 3 0.2
pow grip -1
w 2.0
run 7 0.5
w 3.7
run 3 0.2
check
run 5 2.5
run 4 0.2
bend 60 5.5 0.6
bend -60 5.5 0.6
run 3 0.2
pow shield 1
bend 60 8.0 0.9
w 2.0
run 9 0.5
w 3.7
run 3 0.2
run 7 0.4
run 3 0.2
pow time 0
w 2.0
run 9 0.5
w 3.7
run 3 0.2
w 3.4
run 3 0.2
tube 10 4 90
w 3.7
run 4 0.2
check
pipe 12 1.1 1.6
run 3 0.2
w 2.4
run 3 0.4
bend -50 7.9 0.7
w 3.7
run 3 0.2
run 5 2.5
run 4 0.2
w 2.0
run 11 0.5
w 3.7
run 3 0.2
w 2.4
run 3 0.4
bend 40 6.5 0.8
w 3.7
run 3 0.2
run 3 0.2
river 5 1
run 3 0.2
run 5 2.5
run 4 0.2
check
w 2.0
run 13 0.5
w 3.7
run 3 0.2
run 5 0.7
bend -50 5.5 0.6
bend 50 5.5 0.6
w 2.4
run 3 0.4
bend -40 7.3 0.7
w 3.7
run 3 0.2
run 5 2.5
run 4 0.2
bend 60 6.8 0.7
w 2.4
run 3 0.4
bend -50 7.1 0.5
w 3.7
run 3 0.2
w 2.0
run 11 0.5
w 3.7
run 3 0.2
check
pipe 12 1.3 1.2
run 3 0.2
bend -40 7.4 0.6
w 2.0
run 7 0.5
w 3.7
run 3 0.2
run 6 0.4
bend 40 5.5 0.6
bend -40 5.5 0.6
w 2.4
run 3 0.4
bend 50 6.7 0.9
w 3.7
run 3 0.2
w 2.0
run 7 0.5
w 3.7
run 3 0.2
surf ice
run 8 0.5
surf grass
run 3 0.2
w 4.7
run 3 0.2
goal
level Black Sand|lava|90
w 3.7
run 5 0.3
hills 12 1.0 0.53
run 5 2.5
run 4 0.2
run 3 0.2
pow shield 0
bend -40 5.4 0.6
bend 40 5.4 0.6
w 2.0
run 9 0.5
w 3.7
run 3 0.2
bend 60 7.7 0.9
run 3 0.2
pow time 0
bend -60 5.4 0.6
bend 60 5.4 0.6
hills 10 1.3 0.52
check
run 6 0.7
run 3 0.2
pow slow 1
bend -40 5.4 0.6
bend 40 5.4 0.6
run 5 2.5
run 4 0.2
run 6 0.4
run 3 0.2
pow grip 0
bend -40 5.4 0.6
bend 40 5.4 0.6
bend -60 7.7 0.5
hills 12 1.6 0.37
run 4 0.4
w 2.4
run 3 0.4
bend 50 7.7 0.7
w 3.7
run 3 0.2
w 4.7
run 3 0.2
goal
level Cinder Path|lava|95
w 3.6
run 5 0.3
run 5 2.5
run 4 0.2
bend -60 5.3 0.6
bend 60 5.3 0.6
run 3 0.2
pow slow -1
w 2.4
run 3 0.4
bend -40 6.6 0.7
w 3.6
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 120
w 3.6
run 4 0.2
hills 12 1.4 0.51
run 3 0.2
pow grip 1
bend -40 5.3 0.6
bend 40 5.3 0.6
check
w 2.0
run 13 0.5
w 3.6
run 3 0.2
bend -40 7.7 0.8
run 3 0.2
pow shield 0
w 2.0
run 13 0.5
w 3.6
run 3 0.2
bend -40 5.3 0.6
bend 40 5.3 0.6
run 5 0.7
run 3 0.2
pow time -1
w 3.4
run 3 0.2
tube 12 4 -90
w 3.6
run 4 0.2
check
hills 10 1.3 0.3
w 2.0
run 7 0.5
w 3.6
run 3 0.2
bend 40 5.3 0.6
bend -40 5.3 0.6
pipe 8 1.4 1.4
run 3 0.2
w 4.6
run 3 0.2
goal
level Ember Creek|lava|100
w 3.6
run 5 0.3
hills 10 1.6 0.45
run 5 2.5
run 4 0.2
run 3 0.2
pow grip 0
w 2.4
run 3 0.4
bend -30 6.0 0.5
w 3.6
run 3 0.2
run 5 2.5
run 4 0.2
w 2.0
run 7 0.5
w 3.6
run 3 0.2
run 3 0.2
pow slow 1
hills 12 1.2 0.5
w 3.4
run 3 0.2
tube 14 4 90
w 3.6
run 4 0.2
check
w 2.4
run 3 0.4
bend -50 6.2 0.7
w 3.6
run 3 0.2
run 3 0.2
pow time 1
bend -70 7.6 0.7
bend 60 5.3 0.6
bend -60 5.3 0.6
run 5 2.5
run 4 0.2
run 3 0.2
pow shield 0
bend 40 5.3 0.6
bend -40 5.3 0.6
bend 30 6.2 0.5
run 6 0.4
w 2.0
run 11 0.5
w 3.6
run 3 0.2
hills 16 1.0 0.49
w 2.0
run 9 0.5
w 3.6
run 3 0.2
w 4.6
run 3 0.2
goal
level The Forge|lava|105
w 3.5
run 5 0.3
run 5 2.5
run 4 0.2
w 3.4
run 3 0.2
tube 10 4 60
w 3.5
run 4 0.2
run 3 0.2
pow shield -1
run 5 2.5
run 4 0.2
w 1.9
run 13 0.5
w 3.5
run 3 0.2
bend -60 5.2 0.6
bend 60 5.2 0.6
run 3 0.2
pow time 0
bend -90 7.1 0.6
check
hills 10 1.6 0.31
w 1.9
run 11 0.5
w 3.5
run 3 0.2
run 3 0.2
pow grip -1
hills 16 1.4 0.46
run 4 0.3
bend 70 7.3 0.8
run 3 0.2
pow slow -1
run 5 2.5
run 4 0.2
w 1.9
run 11 0.5
w 3.5
run 3 0.2
check
hills 14 1.2 0.34
run 5 2.5
run 4 0.2
w 2.3
run 3 0.4
bend -30 7.6 0.7
w 3.5
run 3 0.2
bend -60 6.8 1.0
w 4.5
run 3 0.2
goal
level Caldera|lava|105
w 3.5
run 5 0.3
w 1.9
run 11 0.5
w 3.5
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 60
w 3.5
run 4 0.2
run 3 0.2
pow grip 1
w 2.3
run 3 0.4
bend -40 7.0 0.6
w 3.5
run 3 0.2
run 5 2.5
run 4 0.2
hills 12 1.3 0.35
run 3 0.2
pow slow 0
bend -40 5.1 0.6
bend 40 5.1 0.6
check
run 5 0.6
w 1.9
run 11 0.5
w 3.5
run 3 0.2
run 3 0.2
pow shield 0
w 2.3
run 3 0.4
bend -30 5.9 0.8
w 3.5
run 3 0.2
hills 10 1.4 0.44
run 5 2.5
run 4 0.2
run 3 0.2
pow time 1
w 1.9
run 13 0.5
w 3.5
run 3 0.2
run 4 0.3
w 3.4
run 3 0.2
tube 12 4 60
w 3.5
run 4 0.2
check
run 5 2.5
run 4 0.2
w 1.9
run 13 0.5
w 3.5
run 3 0.2
run 8 0.4
w 4.5
run 3 0.2
goal
level Final Descent|lava|205
w 3.4
run 5 0.3
bend 60 5.0 0.6
bend -60 5.0 0.6
w 1.9
run 11 0.5
w 3.4
run 3 0.2
run 3 0.2
pow grip -1
w 3.4
run 3 0.2
tube 10 3 60
w 3.4
run 4 0.2
hills 16 1.6 0.36
w 3.4
run 3 0.2
tube 10 4 -60
w 3.4
run 4 0.2
check
run 3 0.2
pow shield 1
w 1.9
run 11 0.5
w 3.4
run 3 0.2
run 5 2.5
run 4 0.2
w 2.3
run 3 0.4
bend -40 6.7 0.8
w 3.4
run 3 0.2
run 3 0.2
pow slow 1
bend 80 5.9 0.7
pipe 10 1.6 1.3
run 3 0.2
run 4 0.6
run 3 0.2
pow time 0
hills 12 1.4 0.5
check
bend -30 5.7 0.8
w 1.9
run 11 0.5
w 3.4
run 3 0.2
w 2.3
run 3 0.4
bend -50 5.9 0.8
w 3.4
run 3 0.2
bend 60 5.0 0.6
bend -60 5.0 0.6
w 2.3
run 3 0.4
bend -50 6.3 1.0
w 3.4
run 3 0.2
run 5 2.5
run 4 0.2
w 1.9
run 7 0.5
w 3.4
run 3 0.2
hills 16 1.0 0.33
check
w 3.4
run 3 0.2
tube 12 3 120
w 3.4
run 4 0.2
w 2.3
run 3 0.4
bend 40 5.7 0.6
w 3.4
run 3 0.2
w 1.9
run 13 0.5
w 3.4
run 3 0.2
bend -60 6.3 0.9
hills 14 1.4 0.45
w 2.3
run 3 0.4
bend 40 7.2 0.8
w 3.4
run 3 0.2
check
run 5 2.5
run 4 0.2
bend -40 5.0 0.6
bend 40 5.0 0.6
w 1.9
run 9 0.5
w 3.4
run 3 0.2
w 2.3
run 3 0.4
bend -50 6.7 0.7
w 3.4
run 3 0.2
w 1.9
run 11 0.5
w 3.4
run 3 0.2
hills 10 1.3 0.46
w 2.3
run 3 0.4
bend 40 6.4 0.6
w 3.4
run 3 0.2
w 3.4
run 3 0.2
tube 12 3 -60
w 3.4
run 4 0.2
check
w 2.3
run 3 0.4
bend 30 5.8 0.9
w 3.4
run 3 0.2
bend -90 5.7 0.6
bend 50 5.0 0.6
bend -50 5.0 0.6
pipe 12 1.1 1.6
run 3 0.2
run 5 2.5
run 4 0.2
bend 60 5.0 0.6
bend -60 5.0 0.6
w 4.4
run 3 0.2
goal
"""
