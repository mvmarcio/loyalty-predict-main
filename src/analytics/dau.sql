select substr(DtCriacao,0,11) as DtDia,
       count(DISTINCT IdCliente) AS DAU
from transacoes
group by 1
order by DtDia desc

