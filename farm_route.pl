%=================================================================
%              FARM ROUTE FINDER SYSTEM
%=================================================================

:- dynamic(blocked/2).

%=================================================================
%                    FARM MAP
%=================================================================

edge(start_point, nursery_area, 2).
edge(start_point, compost_area, 2).
edge(nursery_area, irrigation_zone, 3).
edge(nursery_area, main_field, 2).
edge(compost_area, main_field, 4).
edge(compost_area, storage_house, 2).
edge(main_field, research_lab, 3).
edge(research_lab, irrigation_zone, 3).
edge(research_lab, destination_crop_zone, 3).
edge(main_field, west_field, 2.5).
edge(storage_house, worker_quarters, 2).
edge(worker_quarters, west_field, 4).
edge(west_field, destination_crop_zone, 2).

%=================================================================
%                 CONNECTIONS (UNDIRECTED)
%=================================================================

connected(A,B,D) :-
    edge(A,B,D),
    \+ blocked(A,B).

connected(A,B,D) :-
    edge(B,A,D),
    \+ blocked(B,A).

%=================================================================
%              HEURISTIC VALUES FOR A* SEARCH
%=================================================================

h(start_point, 8).
h(nursery_area, 6).
h(irrigation_zone, 5).
h(compost_area, 8).
h(main_field, 4).
h(research_lab, 3).
h(storage_house, 7).
h(worker_quarters, 5).
h(west_field, 2).
h(destination_crop_zone, 0).

%=================================================================
%                         MAIN MENU
%=================================================================

go :-
    nl,nl,
    write('============================================================'),nl,
    write('                 FARM ROUTE FINDER SYSTEM                   '),nl,
    write('============================================================'),nl,
    write('                 Welcome to the Farm!                       '),nl,
    write('     Find safe and efficient routes between locations.      '),nl,
    write('------------------------------------------------------------'),nl,nl,
    write('        [1]  Find a Route'),nl,
    write('        [2]  Block a Road'),nl,
    write('        [3]  Unblock a Road'),nl,
    write('        [4]  Show Blocked Roads'),nl,
    write('        [5]  Exit System'),nl,nl,
    write('------------------------------------------------------------'),nl,
    write('        Enter your choice (1-5): '),
    read(Choice),
    handle(Choice).

%=================================================================
%                    OPTION 1 - FIND PATH
%=================================================================

handle(1) :-
    nl,
    write('============================================================'),nl,
    write('                     FIND A ROUTE                            '),nl,
    write('============================================================'),nl,nl,
    write('Enter Start Location: '),
    read(Start),
    nl,
    write('Enter Goal Location: '),
    read(Goal),
    nl,
    write('Searching for available routes...'),nl,nl,
    show_all_paths(Start,Goal),
    nl,
    go.

%=================================================================
%                    OPTION 2 - BLOCK ROAD
%=================================================================

handle(2) :-
    nl,
    write('============================================================'),nl,
    write('                     BLOCK A ROAD                            '),nl,
    write('============================================================'),nl,nl,
    write('Example: main_field. research_lab.'),nl,nl,
    write('Enter First Location: '),
    read(A),
    write('Enter Second Location: '),
    read(B),
    assert(blocked(A,B)),
    nl,
    write('------------------------------------------------------------'),nl,
    write(' SUCCESS: Road has been blocked.'),nl,
    write(' Blocked Road: '),
    write(A-B),nl,
    write('------------------------------------------------------------'),nl,
    nl,
    go.

%=================================================================
%                    OPTION 3 - UNBLOCK ROAD
%=================================================================

handle(3) :-
    nl,
    write('============================================================'),nl,
    write('                    UNBLOCK A ROAD                           '),nl,
    write('============================================================'),nl,nl,
    write('Example: main_field. research_lab.'),nl,nl,
    write('Enter First Location: '),
    read(A),
    write('Enter Second Location: '),
    read(B),
    (
        retract(blocked(A,B))
        ->
        nl,
        write('------------------------------------------------------------'),nl,
        write(' SUCCESS: Road has been unblocked.'),nl,
        write(' Unblocked Road: '),
        write(A-B),nl,
        write('------------------------------------------------------------'),nl
        ;
        nl,
        write('------------------------------------------------------------'),nl,
        write(' NOTICE: No such blocked road was found.'),nl,
        write('------------------------------------------------------------'),nl
    ),
    nl,
    go.

%=================================================================
%                 OPTION 4 - SHOW BLOCKED ROADS
%=================================================================

handle(4) :-
    nl,
    write('============================================================'),nl,
    write('                  BLOCKED ROADS                              '),nl,
    write('============================================================'),nl,nl,
    (
        blocked(_,_)
        ->
        list_blocked
        ;
        write('                 No roads are blocked.'),nl
    ),
    nl,
    write('============================================================'),nl,
    nl,
    go.

%=================================================================
%                    OPTION 5 - EXIT
%=================================================================

handle(5) :-
    nl,
    write('============================================================'),nl,
    write('                 THANK YOU FOR USING                         '),nl,
    write('              FARM ROUTE FINDER SYSTEM                      '),nl,
    write('============================================================'),nl,
    write('                    Goodbye!'),nl,nl.

%=================================================================
%                    INVALID OPTION
%=================================================================

handle(_) :-
    nl,
    write('------------------------------------------------------------'),nl,
    write(' Invalid choice! Please enter a number from 1 to 5.'),nl,
    write('------------------------------------------------------------'),nl,
    nl,
    go.

%=================================================================
%                 DISPLAY BLOCKED ROADS
%=================================================================

list_blocked :-
    forall(
        blocked(A,B),
        (
            write('        * '),
            write(A-B),nl
        )
    ).

%=================================================================
%             DFS - FIND ALL PATHS WITH COST
%=================================================================

dfs_path(Start,Goal,Path,Cost) :-
    dfs_travel(Start,Goal,[Start],RevPath,0,Cost),
    reverse(RevPath,Path).

dfs_travel(Node,Node,Path,Path,Cost,Cost).

dfs_travel(Current,Goal,Visited,Path,CostSoFar,Cost) :-
    connected(Current,Next,StepCost),
    \+ member(Next,Visited),
    NewCost is CostSoFar+StepCost,
    dfs_travel(Next,Goal,[Next|Visited],Path,NewCost,Cost).

%=================================================================
%             BFS - SHORTEST PATH IN STEPS
%=================================================================

bfs(Start,Goal,Path,Cost) :-
    bfs_queue([[Start]],Goal,RevPath),
    reverse(RevPath,Path),
    path_cost(Path,Cost).

bfs_queue([[Goal|Rest]|_],Goal,[Goal|Rest]).

bfs_queue([[Current|Rest]|Other],Goal,Path) :-
    findall(
        [Next,Current|Rest],
        (
            connected(Current,Next,_),
            \+ member(Next,[Current|Rest])
        ),
        NewPaths
    ),
    append(Other,NewPaths,Updated),
    bfs_queue(Updated,Goal,Path).

%=================================================================
%             A* SEARCH - SHORTEST PATH BY COST
%=================================================================

astar(Start,Goal,Path,Cost) :-
    h(Start,H0),
    astar_search([[H0,0,[Start]]],Goal,RevPath,Cost),
    reverse(RevPath,Path).

astar_search([[_,Cost,[Goal|Rest]]|_],Goal,[Goal|Rest],Cost).

astar_search([[_,G,[Current|Rest]]|Others],Goal,Path,Cost) :-
    findall(
        [F2,G2,[Next,Current|Rest]],
        (
            connected(Current,Next,StepCost),
            \+ member(Next,[Current|Rest]),
            G2 is G+StepCost,
            h(Next,H),
            F2 is G2+H
        ),
        Children
    ),
    append(Others,Children,All),
    sort(All,Sorted),
    astar_search(Sorted,Goal,Path,Cost).

%=================================================================
%                    PATH COST HELPER
%=================================================================

path_cost([_],0).

path_cost([A,B|Rest],Cost) :-
    connected(A,B,D),
    path_cost([B|Rest],CostRest),
    Cost is D+CostRest.

%=================================================================
%                    DISPLAY RESULTS
%=================================================================

show_all_paths(Start,Goal) :-
    findall(
        [Pdfs,Cdfs],
        dfs_path(Start,Goal,Pdfs,Cdfs),
        DfsPaths
    ),
    (
        bfs(Start,Goal,Pbfs,Cbfs)
        ->
        true
        ;
        Pbfs=[],
        Cbfs=0
    ),
    (
        astar(Start,Goal,Pa,Ca)
        ->
        true
        ;
        Pa=[],
        Ca=0
    ),
    (
        DfsPaths=[]
        ->
        write('============================================================'),nl,
        write('                    NO PATH FOUND                            '),nl,
        write('============================================================'),nl,nl
        ;
        write('============================================================'),nl,
        write('                    ROUTE RESULTS                            '),nl,
        write('============================================================'),nl,nl,
        write('                    ALL POSSIBLE PATHS                       '),nl,
        write('------------------------------------------------------------'),nl,
        display_paths(DfsPaths),
        write('============================================================'),nl,
        write('                    BFS SHORTEST PATH                        '),nl,
        write('============================================================'),nl,
        write(' Path : '),
        write(Pbfs),nl,
        write(' Cost : '),
        write(Cbfs),nl,nl,
        write('============================================================'),nl,
        write('                    SELECTED SAFE PATH                       '),nl,
        write('============================================================'),nl,nl,
        write(' Path : '),
        write(Pa),nl,
        write(' Cost : '),
        write(Ca),nl,nl,
        write('============================================================'),nl
    ).

%=================================================================
%                  DISPLAY ALL PATHS
%=================================================================

display_paths([]).

display_paths([[P,C]|Rest]) :-
    write(' Path  : '),
    write(P),nl,
    write(' Cost  : '),
    write(C),nl,
    write('------------------------------------------------------------'),nl,
    display_paths(Rest).