# %%
import pandas as pd
import sqlalchemy
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn import cluster
from sklearn import preprocessing

# %%
## Abre conexão com o database transacional
engine = sqlalchemy.create_engine("sqlite:///../../data/loyalty-system/database.db")

# %%

def import_query(path):
    with open(path) as open_file:
        return open_file.read()
    
query = import_query("frequencia_valor.sql")

# %%
df = pd.read_sql(query, engine)
df.head()
df = df[df['qtdePontosPos'] < 4000]

# %%
plt.plot(df['qtdeFrequencia'], df['qtdePontosPos'], 'o')
plt.grid(True)
plt.xlabel("Freq.")
plt.ylabel("Valor")
plt.show()

# %%
minmax = preprocessing.MinMaxScaler()

X = minmax.fit_transform(df[['qtdeFrequencia', 'qtdePontosPos']])

df_X = pd.DataFrame(X, columns = ['normFreq', 'normValor'])
df_X

# %%
kmean = cluster.KMeans(n_clusters=5, random_state = 42)

kmean.fit(X)

df['cluster_calc'] = kmean.labels_
df_X['cluster'] = kmean.labels_

df.groupby(by='cluster_calc')['IdCliente'].count()

# %%
sns.scatterplot(data = df,
                x = 'qtdeFrequencia',
                y = 'qtdePontosPos',
                hue = 'cluster_calc',
                palette = 'deep')
plt.hlines(y=1500, xmin=0, xmax=25, colors="red")
plt.hlines(y=750, xmin=0, xmax=25, colors="red")
plt.vlines(x=4, ymin=0, ymax=750, colors="red")
plt.vlines(x=10, ymin=0, ymax=3000, colors="red")
plt.grid()

# %%
sns.scatterplot(data = df,
                x = 'qtdeFrequencia',
                y = 'qtdePontosPos',
                hue = 'cluster',
                palette = 'deep')
plt.grid()

# %%
