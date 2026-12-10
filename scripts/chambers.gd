extends RefCounted
## Positions are in the 1280 x 720 design space. Y is the walkable surface.
## pads [x,y,optional pulse duration]; walls [x,zero-based pad,invert];
## platforms [left,y,width,optional controlling pad]; lift [left,width,top,pad].
const SECTORS = ["Incubation", "The Conservatory", "Turbine Hall", "Chronosphere"]
const ROOMS = [
 {
 "title":"First Trace", "spawn":100, "exit":[1150,334], "slots":1,
 "pads":[[321,550]], "platforms":[[449,442,244],[787,334,493]],
 "shard":[625,283], "goal":"Use an echo to hold A. Reach the gold door.",
 "hint":"Stop on A and press E. On the next loop, jump right from A, then jump again."},
 {
 "title":"Counterweight", "spawn":356, "exit":[1150,224], "slots":1,
 "pads":[[145,438]], "platforms":[[0,438,282],[768,224,512]], "lift":[476,230,328,0],
 "shard":[89,280], "goal":"Jump left to A. Record the switch, then ride the lift.",
 "hint":"Save on A. Next time, run to the middle of the lift and wait before jumping right."},
 {
 "title":"Split Signal", "spawn":356, "exit":[1150,224], "slots":2,
 "pads":[[144,550],[159,224]], "platforms":[[0,224,401],[773,224,507]], "lift":[476,230,328,0],
 "shard":[1190,491], "goal":"Power the lift with A. Both A and B must stay lit.",
 "hint":"Record A, then take the lift and jump left to save on B. Ride it again and go right."},
 {
 "title":"Bookends", "spawn":640, "exit":[640,326], "slots":2,
 "pads":[[136,438],[1144,438]], "platforms":[[0,438,327],[953,438,327],[454,326,372]],
 "shard":[640,168], "goal":"Keep both flanks occupied. Climb back to the center.",
 "hint":"Run and jump out to each side on separate loops. On the third, climb from either side."},
 {
 "title":"Hard Light", "spawn":1000, "exit":[128,221], "slots":2,
 "pads":[[1170,550],[520,330]], "platforms":[[765,440,229,0],[395,330,244,0],[0,221,270]],
 "shard":[110,492], "goal":"A solidifies the dotted platforms. Climb against the flow.",
 "hint":"Save on A. Use both light bridges to record B. Run the same path and continue left."},
 {
 "title":"Interlock", "spawn":295, "exit":[507,222], "slots":3,
 "pads":[[111,550],[1150,438],[722,330]], "walls":[[387,0,false]],
 "platforms":[[935,438,345],[633,330,208,1],[413,222,188]],
 "shard":[1210,269], "goal":"A opens the field. B powers the bridge. Find C above it.",
 "hint":"Leave an echo on each plate in order. Approach C from the far right and jump left again."},
 {
 "title":"Afterglow", "spawn":93, "exit":[1150,334], "slots":0,
 "pads":[[344,550,3.0]], "platforms":[[471,443,228],[831,334,449]],
 "shard":[739,267], "goal":"No echoes. Amber pads fire once per step. Beat the pulse.",
 "hint":"Keep running as you cross A. Jump just past it, then jump near the end of the ledge."},
 {
 "title":"Two Notes", "spawn":176, "exit":[119,326], "slots":1,
 "pads":[[373,550,3.2],[1112,550]], "platforms":[[0,326,277],[405,439,245]],
 "shard":[766,407], "goal":"One echo. Two switches. Keep moving after the first pulse.",
 "hint":"Cross A and save on B in the same recording. Next loop, climb back to the left door."},
 {
 "title":"Closing Time", "spawn":348, "exit":[1150,332], "slots":1,
 "pads":[[130,550]], "walls":[[631,0,true]], "platforms":[[691,440,216],[994,332,286]],
 "shard":[470,385], "goal":"A closes the magenta field. Press S to record a wait.",
 "hint":"Start with S. Wait at least a second, then run left and save A. Next loop, sprint right."},
 {
 "title":"The Airlock", "spawn":236, "exit":[1150,326], "slots":2,
 "pads":[[109,550],[450,438]], "walls":[[598,0,false],[806,1,true]],
 "platforms":[[321,438,244,0],[840,437,182],[1070,326,210]],
 "shard":[966,264], "goal":"Pass the first field after A and the second before B.",
 "hint":"Save A immediately. Start with S and wait two seconds before jumping to B. Then run right."},
 {
 "title":"Rush Hour", "spawn":655, "exit":[122,224], "slots":2,
 "pads":[[108,550],[1172,550,2.7],[885,438,1.9]], "platforms":[[776,438,221],[0,224,367]],
 "lift":[445,228,328,0], "shard":[655,168],
 "goal":"Coordinate a lift ride with two pulses on the right.",
 "hint":"Save A. Wait about 2 seconds, cross B, then jump back left to C and save. Ride the lift left."},
 {
 "title":"Crossfade", "spawn":275, "exit":[506,222], "slots":2,
 "pads":[[120,438],[719,550,3.3],[1160,438]], "walls":[[374,0,false],[903,1,false]],
 "platforms":[[0,438,260],[952,438,328],[633,330,186,1],[410,222,188]],
 "shard":[1168,293], "goal":"One pulse controls both a gate and a bridge. Climb back fast.",
 "hint":"Record A. Cross B and jump to C in one take. On the final run, jump left from C twice."},
 {
 "title":"Slingshot", "spawn":150, "exit":[120,224], "slots":2,
 "pads":[[415,550,5.5],[1150,550],[976,224]], "platforms":[[0,224,445],[915,224,365,1]],
 "lift":[567,227,328,0], "shard":[1204,166],
 "goal":"The lift has a 5.5-second charge. Reach both balconies.",
 "hint":"In one take, cross A and save B. Use the lift to save C, then jump left on the last ride."},
 {
 "title":"Deadlock", "spawn":639, "exit":[1164,228], "slots":3,
 "pads":[[1111,550],[129,550],[398,438]], "walls":[[550,0,false],[806,2,true]],
 "platforms":[[281,438,222,1],[835,440,156],[1060,332,220],[1040,228,240]],
 "shard":[111,411], "goal":"A unlocks the west. C seals the east. Route three echoes.",
 "hint":"Record A, then B. Wait for B to build the bridge before jumping onto C. Go east on the final run."},
 {
 "title":"Convergence", "spawn":636, "exit":[641,328], "slots":2,
 "pads":[[146,438],[101,550,2.35],[1188,550,1.65]], "platforms":[[0,438,330],[463,328,354],[950,438,330]],
 "shard":[633,178], "goal":"Synchronize both pulses with the high switch and the center door.",
 "hint":"Run under A to B, then jump straight up and save A. Save C in a second take. Climb to the center."},
 {
 "title":"Last Signal", "spawn":352, "exit":[1151,224], "slots":3,
 "pads":[[122,550],[153,224],[910,550,2.1],[1150,550,2.5]], "walls":[[792,1,false],[1003,2,true]],
 "platforms":[[0,224,387],[842,224,438]], "lift":[483,230,328,0], "shard":[635,171],
 "goal":"Four signals. Three echoes. Cross the last field before C fires.",
 "hint":"Save A, then B. From the floor, wait for B, jump over C to D, then run back to C. Ride the lift and jump right as B lights."}
]
