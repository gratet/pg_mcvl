
TODO: Revise if these two pairs are homonym variables in the pension tables.
    status_leave_date 			, --2004
    status_leave			, --2004
--    status	 			, --2005-2022
--    status_date 			, --2005-2022

## Imports
TODO: Todo en SQL creando una función para la importación??? El único problema es el uso de patrones para detectar los ficheros.

```bash
for table in person enrollment contribution_1_9 contribution_10_12 contribution_13 pension cohabitating tax_data; do
    docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2021 --datatable $table"
done
```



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
```
