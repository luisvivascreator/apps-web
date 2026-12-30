"""Número interno de versión para Android: 1.0.1 -> 10001. Debe subir en cada versión."""
import sys
a, b, c = (list(map(int, sys.argv[1].split('.'))) + [0, 0])[:3]
print(a * 10000 + b * 100 + c)
