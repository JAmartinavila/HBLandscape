#!/usr/bin/env python3
"""Verifica presencia, legibilidad y recuentos de referencia. NO ejecuta R ni valida el SEM."""
from pathlib import Path
import csv
root=Path(__file__).resolve().parents[1]
files=list((root/'data/gps_raw').glob('*.csv'))
assert len(files)==13,f'Faltan archivos GPS: {len(files)}/13'
requirements=['data/model/analysis_table.csv','data/inputs/fieldwork_periods.csv',
  'data/inputs/nests_by_bird_year.csv','data/reference/gps_historical_flags.csv',
  'data/spatial/attacks.gpkg','data/spatial/forest.gpkg',
  'data/spatial/forest_edges.gpkg','data/spatial/buildings.gpkg',
  'data/spatial/canopy_2020.tif','data/spatial/kde90.gpkg']
missing=[x for x in requirements if not (root/x).exists()]
assert not missing,f'Faltan entradas: {missing}'
with (root/'data/model/analysis_table.csv').open(encoding='utf8') as f:
 reader=csv.DictReader(f)
 rows=list(reader)
assert len(rows)==14984,len(rows)
assert len(set(x['id3'] for x in rows))==len(rows)
assert {int(float(x['escale'])) for x in rows}==set(range(100,1001,100))
print('OK: 13 archivos GPS, entradas espaciales, matriz histórica de 14.984 filas y 10 escalas.')
print('IMPORTANTE: NO verifica ejecución de scripts R, valores del dosel ni resultados del SEM.')
