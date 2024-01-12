

## Imports
TODO: Todo en SQL creando una función para la importación??? El único problema es el uso de patrones para detectar los ficheros.

docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable person"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable enrollment"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_1_12"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_1_13"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable pension"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable cohabitating"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable tax_data"



## Removing duplicates

IPF duplicados: Ver "pensionistas de orfandad". ¿Quedarnos solamente con los mayores (p.ej. padres)?

`SELECT * FROM check_duplicate_person('mcvl2020');`

