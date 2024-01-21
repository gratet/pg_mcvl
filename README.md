
TODO: Revise if these two pairs are homonym variables in the pension tables.
    status_leave_date 			, --2004
    status_leave			, --2004
--    status	 			, --2005-2022
--    status_date 			, --2005-2022

## Imports
TODO: Todo en SQL creando una función para la importación??? El único problema es el uso de patrones para detectar los ficheros.

```bash
for table in person enrollment contribution_1_9 contribution_10_12 contribution_13 pension cohabitating tax_data; do
    docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable $table"
done
```



## Removing duplicates



## Indexing


