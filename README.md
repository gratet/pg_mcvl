
TODO: Revise if these two pairs are homonym variables in the pension tables.
    status_leave_date 			, --2004
    status_leave			, --2004
--    status	 			, --2005-2022
--    status_date 			, --2005-2022

## Imports
TODO: Todo en SQL creando una función para la importación??? El único problema es el uso de patrones para detectar los ficheros.

docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable person"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable enrollment"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_1_9"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_10_12"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_13"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable pension"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable cohabitating"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable tax_data"



## Removing duplicates

IPF duplicados: Ver "pensionistas de orfandad". ¿Quedarnos solamente con los mayores (p.ej. padres)?

`SELECT * FROM check_duplicate_person('mcvl2020');`


## Indexing

Once the functions are available do:
```sql
SELECT update_indexes_for_person('mcvl2020');
SELECT update_indexes_for_enrollment('mcvl2020');
SELECT update_indexes_for_contribution('mcvl2020');
SELECT update_indexes_for_pension('mcvl2020');
SELECT update_indexes_for_cohabitating('mcvl2020');
SELECT update_indexes_for_tax_data('mcvl2020');

SELECT update_indexes_for_person('mcvl2019');
SELECT update_indexes_for_enrollment('mcvl2019');
SELECT update_indexes_for_contribution('mcvl2019');
SELECT update_indexes_for_pension('mcvl2019');
SELECT update_indexes_for_cohabitating('mcvl2019');
SELECT update_indexes_for_tax_data('mcvl2019');

```
