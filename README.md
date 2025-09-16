# AnnData scaling

Compare the scaling of Python and R `AnnData` implementations

## Steps

1. Generate datasets

```shell
python scripts/generate_h5ads.py
```

2. Measure peak memory

```shell
bash scripts/load_python.sh
bash scripts/load_r.sh
```

3. Measure in-memory size

```shell
python inmemory_python.py
```
