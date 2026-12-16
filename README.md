# Measure a syndication tree

**Podcast distribution** · [Watch the animated Workbench lesson](https://originchaindb.com/university/#3409) · [Market Store](https://originchaindb.com/university/animated/market-store/index.html#measure-a-syndication-tree)

**How far did the episode travel?** A podcast host sends an episode to two feeds. Those feeds can publish it again. Counting just the first handoffs misses part of the audience network.

Draw a ring around the host for direct copies. A second ring holds feeds receiving the episode through another publisher.

## Get the project

Use Python 3.12. The included sample is fictional. You can start with the offline preview without credentials.

```sh
git clone https://github.com/originchaindb/example-measure-a-syndication-tree.git
cd example-measure-a-syndication-tree
python3 -m venv .venv
source .venv/bin/activate
python run.py --check
```

On Windows activate the environment with `.venv\Scripts\Activate.ps1`. The preview uses SQLite in memory. For the actual OriginChainDB exercise, continue below.

## Sample data

The editable input is [sample.json](sample.json). Each row has a unique `id`.

| id | parent |
| --- | --- |
| Host | NULL |
| Local | Host |
| Global | Host |
| Campus | Local |
| Arts | Local |

## Connect OriginChainDB

1. Create or choose a **development** database in [OriginChainDB](https://originchaindb.com/). Open **Connect** and copy its complete HTTPS database URL. Use a database access token that can create, insert into and read the sample table. Leave production data out of the exercise.
2. In a Bash or Zsh terminal, install the [Python SDK](https://github.com/originchaindb/originchaindb-python) and set the connection for this session. Paste the token at the hidden prompt. Keep it out of files and source control.

```sh
python -m pip install -r requirements.txt
export OC_URL='https://replace-with-the-database-address-from-Connect'
printf 'Database token > '
read -rs OC_TOKEN
echo
export OC_TOKEN
python run.py --live --load --check
```

3. The first load creates `unishop.feeds` and inserts the sample. Rerun with `python run.py --live --check` to read it without loading again. If a load fails partway, inspect that table first and start the exercise in a fresh sandbox. The script never drops an existing table.
4. To follow along in Workbench instead, open SQL and run [workbench.sql](workbench.sql) one statement at a time. Skip CREATE and INSERT if the sample already exists.

## Read the results

### 1. Inspect the data

```sql
SELECT COUNT(*) AS direct
FROM unishop.feeds
WHERE parent = 'Host';
```

Count feeds that name Host as their source. We get two direct copies.

### 2. Answer the question

```sql
SELECT a.id, b.id
FROM unishop.feeds a
JOIN unishop.feeds b ON a.parent = b.id
WHERE b.parent = 'Host'
ORDER BY a.id;
```

Look through each parent to find the second ring. Arts and Campus receive their copy through Local.

```json
[
  {
    "a.id": "Arts",
    "b.id": "Local"
  },
  {
    "a.id": "Campus",
    "b.id": "Local"
  }
]
```

[expected.json](expected.json) contains both results captured on OriginChainDB. The check compares row values and counts without requiring a particular display order.

## Take it further

Define a node for every card in [graph.toml](graph.toml). A `copies` edge goes from the card to its `parent`. The SDK registers `unishop.feeds_graph` once, writes the nodes and reads native graph neighbours from OriginChainDB. The walk keeps a visited path so a loop cannot run forever. Compare the output to the SQL result. The graph is a separate snapshot of sample.json. Use a new database if you change that file.

After the connected sample run, leave the environment variables set and run `python explore.py`.

## Try a change

Feeds are distribution points. You still need separate listening data to count actual people.

Edit a local copy of `sample.json` and run `python run.py`. Leave off `--check` when you change the input. For a new connected run, use a fresh development database. Clear the terminal variables when you finish with `unset OC_TOKEN OC_URL`.
