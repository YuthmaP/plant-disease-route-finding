% =============================================================
%      PLANT DISEASE DETECTION ROBOT- ROUTE FINDING SYSTEM
%      BFS, DFS & A*
% =============================================================

/* ======================================
Location names

Start (S)= Farm Entrance
A = Nursery Area
B = Irrigation Zone
C = Compost Area
D = Main Field
E = Research Lab
F = Storage House
G = Worker Quarters
H = West Field
T = Destination (High Priority Crop Zone)

Blocked Road = B <-> D
========================================= */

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


/* ===== 3. Blocked Road ===== */

blocked(b, d).


/* ===== 4. Heuristic Values ===== */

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


/* ===== 5. Valid Movement ===== */

move(X, Y, C) :-
    road(X, Y, C),
    \+ blocked(X, Y).

move(X, Y, C) :-
    road(Y, X, C),
    \+ blocked(Y, X).


/* ===== 6. BFS ===== */

bfs(Start, Goal, Path) :-
    bfs_queue([[Start]], Goal, Path).

bfs_queue([[Goal|Rest]|_], Goal, Path) :-
    reverse([Goal|Rest], Path).

bfs_queue([[Current|Rest]|Queue], Goal, Path) :-
    findall(
        [Next, Current|Rest],
        (
            move(Current, Next, _),
            \+ member(Next, [Current|Rest])
        ),
        NewPaths
    ),
    append(Queue, NewPaths, NewQueue),
    bfs_queue(NewQueue, Goal, Path).


/* ===== 7. DFS ===== */

dfs(Start, Goal, Path) :-
    dfs_search(Start, Goal, [Start], Path).

dfs_search(Goal, Goal, _, [Goal]).

dfs_search(Current, Goal, Visited, [Current|Rest]) :-
    move(Current, Next, _),
    \+ member(Next, Visited),
    dfs_search(
        Next,
        Goal,
        [Next|Visited],
        Rest
    ).


/* ===== 8. Path Cost ===== */

path_cost([_], 0).

path_cost([A, B|Rest], Cost) :-
    move(A, B, Distance),
    path_cost([B|Rest], Remaining),
    Cost is Distance + Remaining.


/* ===== 9. A* ===== */

astar(Start, Goal, Path, Cost) :-
    h(Start, H),
    F is H,
    astar_search(
        [state(Start, [Start], 0, F)],
        Goal,
        Path,
        Cost
    ).

astar_search(
    [state(Goal, ReversePath, G, _)|_],
    Goal,
    Path,
    G
) :-
    reverse(ReversePath, Path).

astar_search(
    [state(Current, CurrentPath, G, _)|Open],
    Goal,
    FinalPath,
    FinalCost
) :-
    findall(
        state(Next, [Next|CurrentPath], NewG, NewF),
        (
            move(Current, Next, Distance),
            \+ member(Next, CurrentPath),
            NewG is G + Distance,
            h(Next, H),
            NewF is NewG + H
        ),
        Children
    ),

    append(Open, Children, NewOpen),

    sort_open(NewOpen, SortedOpen),

    astar_search(
        SortedOpen,
        Goal,
        FinalPath,
        FinalCost
    ).


/* ===== Sort A* Open List ===== */

sort_open(Open, Sorted) :-
    predsort(compare_states, Open, Sorted).


/* ===== Compare A* States ===== */

compare_states(
    Order,
    state(_, _, G1, F1),
    state(_, _, G2, F2)
) :-
    compare(FOrder, F1, F2),
    (
        FOrder == (=)
        ->
        compare(Order, G1, G2)
        ;
        Order = FOrder
    ).


/* ===== 10. Display Path ===== */

display_path([]).

display_path([Node]) :-
    location(Node, Location),
    write(Location).

display_path([Node|Rest]) :-
    location(Node, Location),
    write(Location),
    write(' -> '),
    display_path(Rest).


/* ===== 11. Display Results ===== */

display_result(Algorithm, Path) :-
    path_cost(Path, Cost),
    length(Path, Length),
    Steps is Length - 1,
    nl,
    write('=================== '),
    write(Algorithm),
    writeln(' ==================='),
    write('Path: '),
    display_path(Path),
    nl,
    write('Steps: '),
    write(Steps),
    nl,
    write('Total Cost: '),
    format('~2f km', [Cost]),
    nl.


/* ===== 12. Run ===== */

run :-
    bfs(s, t, BFSPath),
    dfs(s, t, DFSPath),
    astar(s, t, AStarPath, AStarCost),

    display_result('BFS', BFSPath),
    display_result('DFS', DFSPath),
    display_result('A*', AStarPath),

    nl,
    writeln('=================================================================================='),
    writeln('                       BEST & SAFE FINAL PATH                                     '),
    writeln('=================================================================================='),
    write('Path: '),
    display_path(AStarPath),
    nl,
    write('Total Cost: '),
    format('~2f km', [AStarCost]),
    nl,
    writeln('Blocked road B <-> D was avoided.'),
    writeln('==================================================================================').
