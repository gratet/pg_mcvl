
To import new persons

```bash
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 2019 --datatable person"
```


```bash
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable enrollment"
```

```bash
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_1_12"
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable contribution_13"
```


```bash
docker exec -it postgis /bin/bash -c "/project/src/import/load-data.sh --dataset 2020 --datatable cohabitating"
```
