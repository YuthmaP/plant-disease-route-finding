% =========================================
%      PLANT DISEASE DETECTION ROBOT
% =========================================

/* ========================================
1️⃣ Location names

Start (S)= Farm Enterence
A = Nursery Area
B = Irrigation Zone
C = Compost Area
D = Main Field
E = Research Lab
F = Storage House
G = Worker Quarters
H = West Field
T = Destination (High Priority Crop Zone)

Blocked Road=  B -> D

========================================== */

:- dynamic(blocked/2).

/* ===== 1. Location Names ===== */

location(s, 'Farm Entrance').
location(a, 'Nursery Area').
location(b, 'Irrigation Zone').
location(c, 'Compost Area').
location(d, 'Main Field').
location(e, 'Research Lab').
location(f, 'Storage House').
location(g, 'Worker Quarters').
location(h, 'West Field').
location(t, 'Destination').

% 2️⃣ Farm roads + distances

/* ===== 2. Road / Distance Facts ===== */

road(s, a, 2).
road(s, c, 2).

road(a, b, 3).
road(a, d, 2).

road(c, d, 4).
road(c, f, 2).

road(b, e, 3).
road(b, d, 4).

road(d, e, 3).
road(d, h, 2.5).

road(e, t, 3).

road(f, g, 2).

road(g, h, 4).

road(h, t, 2).

% 3️⃣ Blocked road

/* ===== 3. Blocked Road ===== */

blocked(b, d).

/* ===== 4. Heuristic Values ===== */

️% 4️⃣ Heuristic Values

h(s, 7.0).
h(a, 6.0).
h(b, 5.0).
h(c, 6.5).
h(d, 4.0).
h(e, 3.0).
h(f, 6.0).
h(g, 5.0).
h(h, 2.0).
h(t, 0.0).

️% 5️⃣ Valid movement

/* ===== 5. Valid Movement ===== */

move(X, Y, Cost) :-
    road(X, Y, Cost),
    \+ blocked(X, Y).

move(X, Y, Cost) :-
    road(Y, X, Cost),
    \+ blocked(Y, X).

% 6️⃣ BFS

% 7️⃣ DFS

dfs(Start, Goal, Path, Cost) :-
    dfs_search(Start, Goal, [Start], Path, 0, Cost).

dfs_search(Goal, Goal, Visited, Path, Cost, Cost) :-
    reverse(Visited, Path).

dfs_search(Current, Goal, Visited, Path, CostSoFar, TotalCost) :-
    move(Current, Next, StepCost),
    \+ member(Next, Visited),
    NewCost is CostSoFar + StepCost,
    dfs_search(
        Next,
        Goal,
        [Next|Visited],
        Path,
        NewCost,
        TotalCost
    ).

run_dfs(Start, Goal) :-
    ( dfs(Start, Goal, Path, Cost) ->
        format("DFS Path: ~w~n", [Path]),
        format("Total Distance: ~w km~n", [Cost])
    ;
        format("No path found from ~w to ~w~n", [Start, Goal])
    ).

% 8️⃣ Path cost + steps

% 9️⃣ A* + heuristic
/* ===== A* Search (Shortest Path in terms of distance) ===== */
astar(Start, Goal, Path, Cost) :-
    h(Start, H0),
    astar_search(
        [[H0, 0, [Start]]],
        Goal,
        RevPath,
        Cost
    ),
    reverse(RevPath, Path).

astar_search(
    [[_, Cost, [Goal|Rest]]|_],
    Goal,
    [Goal|Rest],
    Cost
).

astar_search(
    [[F, G, [Current|Rest]]|Others],
    Goal,
    Path,
    Cost) :-
    findall(
        [F2, G2, [Next, Current|Rest]],
        (
            move(Current, Next, StepCost),
            \+ member(Next, [Current|Rest]),
            G2 is G + StepCost,
            h(Next, H),
            F2 is G2 + H
        ),
        Children
    ),
    append(Others, Children, All),
    sort(All, Sorted),
    astar_search(Sorted, Goal, Path, Cost).

% 🔟 Display results

% 1️⃣1️⃣ Compare BFS, DFS and A*
