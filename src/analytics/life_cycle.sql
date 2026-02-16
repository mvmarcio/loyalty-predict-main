with tb_daily as (
select DISTINCT
       IdCliente,
       substr(DtCriacao, 0, 11) as dtDia
from transacoes
where DtCriacao < '{date}'
),

tb_idade as (
select IdCliente,
       min(dtDia) as dtPrimeiraTransacao,
       max(dtDia) as dtUltimaTransacao,
       cast(max(julianday('{date}') - julianday(dtDia)) as int) as qtdeDiasPrimeiraTrans,
       cast(min(julianday('{date}') - julianday(dtDia)) as int) as qtdeDiasUltimaTrans
from tb_daily
group by IdCliente),

tb_rn as (
select *,
       row_number() over (PARTITION BY IdCliente ORDER BY dtDia DESC) as rnDia
from tb_daily
),

tb_penultima_ativacao as (
select *,
       cast(julianday('{date}') - julianday(dtDia) as int) as qtdeDiasPenultimaTrans
from tb_rn
where rnDia = 2
),

tb_life_cycle as (
select t1.*,
       t2.qtdeDiasPenultimaTrans,
       case 
            when qtdeDiasPrimeiraTrans <= 7 then '01-CURIOSO'
            when qtdeDiasUltimaTrans <= 7 and qtdeDiasPenultimaTrans - qtdeDiasUltimaTrans <= 14 then '02-FIEL'
            when qtdeDiasUltimaTrans BETWEEN 8 and 14 then '03-TURISTA'
            when qtdeDiasUltimaTrans BETWEEN 15 and 27 then '04-DESENCANTADA'
            when qtdeDiasUltimaTrans > 28 then '05-ZUMBI'
            when qtdeDiasUltimaTrans <= 7 and qtdeDiasPenultimaTrans - qtdeDiasUltimaTrans BETWEEN 15 and 27 then '02-RECONQUISTADO'
            when qtdeDiasUltimaTrans <= 7 and qtdeDiasPenultimaTrans - qtdeDiasUltimaTrans >= 28 then '02-REBORN'
        END as descLifeCycle
from tb_idade as t1
left join tb_penultima_ativacao  as t2
on t1.idCliente = t2.idCliente
),

tb_freq_valor as (
select IdCliente,
       count(distinct substr(DtCriacao, 0, 11)) as qtdeFrequencia,
       sum(case when QtdePontos > 0 then QtdePontos ELSE 0 END) as qtdePontosPos,
       sum(abs(QtdePontos)) as qtdePontosAbs
from transacoes
where DtCriacao < '{date}'
      and DtCriacao >= date('{date}', '-28 day')
GROUP BY 1
order by qtdeFrequencia DESC),

tb_cluster as (
SELECT *,
       case 
            when qtdeFrequencia <= 10 and qtdePontosPos >= 1500 then '12-HYPER'
            when qtdeFrequencia > 10 and qtdePontosPos >= 1500 then '22-EFICIENTE'
            when qtdeFrequencia <= 10 and qtdePontosPos >= 750 then '11-INDECISO'
            when qtdeFrequencia > 10 and qtdePontosPos >= 750 then '21-ESFORÇADO'
            when qtdeFrequencia < 5 then '00-LURKER'
            when qtdeFrequencia <= 10 then '01-PREGUIÇOSO'
            when qtdeFrequencia > 5 then '20-POTENCIAL'
       end as cluster
from tb_freq_valor)

select date('{date}', '-1 day') as dtRef,
       t1.*,
       t2.qtdeFrequencia,
       t2.qtdePontosPos,
       t2.cluster
from tb_life_cycle as t1
left join tb_cluster as t2
on t1.IdCliente = t2.IdCliente