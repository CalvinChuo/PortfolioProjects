import pandas as pd
import seaborn as sns
import numpy as np
from IPython.display import display
import matplotlib
import matplotlib.pyplot as plt
plt.style.use('ggplot')
from matplotlib.pyplot import figure

# %%
matplotlib.rcParams['figure.figsize'] = (12,8)

#Read in the data
df = pd.read_csv(r'C:\Users\Calvin\Documents\Data analysis\movies.csv\movies.csv')
#print(df.head())
for col in df.columns:
    #print(col + ': ' + str(df[col].isna().sum()) )
    continue

#Fill in missing values
df['rating'] = df['rating'].fillna('-')
df['released'] = df['released'].fillna('-')
df['score'] = df['score'].fillna(0)
df['votes'] = df['votes'].fillna(0).astype('int64')
df['writer'] = df['writer'].fillna('-')
df['star'] = df['star'].fillna('-')
df['country'] = df['country'].fillna('-')
df['budget'] = df['budget'].fillna(0).astype('int64')
df['gross'] = df['gross'].fillna(0).astype('int64')
df['company'] = df['company'].fillna('-')
df['runtime'] = df['runtime'].fillna(0).astype('int64')

#Data cleaning
#print(df.head())
#print(df[df['writer']=='-'])
df['released_year'] = df['released'].str.split().str[2]
#print(df['released_year'])
df['released_year'] = pd.to_numeric(df['released_year'],errors='coerce')
#df['released_year'] = df['released_year'].astype('int64')
print(df.dtypes)
df['released_year'] = df['released_year'].fillna(df['year'])
df['released_year'] = df['released_year'].astype('int64')
#display(df[df['year'] != df['released_year']])
df = df.drop(columns='year')

df = df.sort_values(by=['gross'], ascending=False)
pd.set_option('display.max_rows', None)
#display(df)

#Drop duplicates
df['company'] = df['company'].drop_duplicates().sort_values(ascending=False)
#display(df['company'])


#Correlation
#Scatter plot with budget vs gross
plt.scatter(x=df['budget'],y=df['gross'])
plt.title('Budget Vs Gross Earnings')
plt.xlabel('Budget for Film')
plt.ylabel('Gross Earnings')
#plt.show()
df.sort_values(by=['gross'],inplace=True,ascending=False)
display(df.head())

#Plot budget vs gross using seaborn
#Add best-fit line
sns.regplot(x='budget',y='gross',data=df, scatter_kws={'color':'red'},line_kws={'color':'blue'})
#plt.show()

#Looking at Correlation
display(df.corr(numeric_only=True))         #pearson
#display(df.corr(numeric_only=True,method='kendall'))
#display(df.corr(numeric_only=True,method='spearman'))

correlation_matrix = df.corr(numeric_only=True)
sns.heatmap(correlation_matrix, annot=True)
plt.title('Correlation Matric for Numeric Features')
plt.xlabel('Movie Features')
plt.ylabel('Movie Features')
#plt.show()

#Numeric representation for company
df_numerized = df
for col in df_numerized.columns:
    if (df_numerized[col].dtypes == 'str'):
        df_numerized[col] = df_numerized[col].astype('category')
        df_numerized[col] = df_numerized[col].cat.codes

#display(df_numerized)
df_numerized.sort_values(by=['gross'],inplace=True,ascending=False)
#display(df_numerized.head())
#display(df_numerized.corr())

correlation_matrix = df_numerized.corr(numeric_only=True)
sns.heatmap(correlation_matrix, annot=True)
plt.title('Correlation Matric for Numeric Features')
plt.xlabel('Movie Features')
plt.ylabel('Movie Features')
#plt.show()

correlation_pairs = df_numerized.corr().unstack()
display(correlation_pairs.sort_values()[(correlation_pairs > 0.5) & (correlation_pairs != 1)])

#Correlation Result
#Gross and Budget (Highest and strong)
#Votes and Gross (2nd Highest and moderate strong)