"""A9 Exercise 2: check that a map separates correct A* from a heuristic-only search.

On the user's first map (wall at x = 3, y = 1..5) greedy best-first also finds
10 steps, so the "accumulated movement cost" failure message could never fire.
This script prints the shortest path length (BFS, unit costs) and the range
of path lengths a heuristic-only search finds over all 24 neighbour orders and
both tie-break rules (FIFO and LIFO among equal h). A map separates the two
when the greedy minimum is above the shortest length.

    python prompts/a9_astar_map_check.py
"""
import heapq
import itertools
from collections import deque

N = 7
DIRS = [(1, 0), (-1, 0), (0, 1), (0, -1)]
START, GOAL = (1, 3), (5, 3)
FIRST_MAP = {(3, y) for y in range(1, 6)}
SECOND_MAP = FIRST_MAP | {(2, 1), (4, 3), (5, 4)}


def neighbours(cell, walls, order):
    for dx, dy in order:
        n = (cell[0] + dx, cell[1] + dy)
        if 0 <= n[0] < N and 0 <= n[1] < N and n not in walls:
            yield n


def shortest(walls):
    queue, dist = deque([START]), {START: 0}
    while queue:
        c = queue.popleft()
        if c == GOAL:
            return dist[c]
        for n in neighbours(c, walls, DIRS):
            if n not in dist:
                dist[n] = dist[c] + 1
                queue.append(n)
    return None


def greedy(walls, order, lifo):
    h = lambda c: abs(c[0] - GOAL[0]) + abs(c[1] - GOAL[1])
    count = itertools.count()
    sign = -1 if lifo else 1
    open_set, parent = [(h(START), 0, START)], {START: None}
    while open_set:
        _, _, c = heapq.heappop(open_set)
        if c == GOAL:
            steps = 0
            while parent[c]:
                c = parent[c]
                steps += 1
            return steps
        for n in neighbours(c, walls, order):
            if n not in parent:
                parent[n] = c
                heapq.heappush(open_set, (h(n), sign * next(count), n))
    return None


for name, walls in (("first map", FIRST_MAP), ("second map", SECOND_MAP)):
    lengths = [greedy(walls, list(p), lifo) for p in itertools.permutations(DIRS) for lifo in (False, True)]
    best = shortest(walls)
    print(f"{name}: A* (shortest) {best}; heuristic-only {min(lengths)}..{max(lengths)}; separates: {min(lengths) > best}")
