with tb_freq_valor as (
select IdCliente,
       count(distinct substr(DtCriacao, 0, 11)) as qtdeFrequencia,
       sum(case when QtdePontos > 0 then QtdePontos ELSE 0 END) as qtdePontosPos,
       sum(abs(QtdePontos)) as qtdePontosAbs
from transacoes
where DtCriacao < '2025-09-01'
      and DtCriacao >= date('2025-09-01', '-28 day')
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

select *
from tb_cluster


