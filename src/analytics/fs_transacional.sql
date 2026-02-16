with tb_transacao as (
select *,
       substr(DtCriacao,0,11) as dtDia,
       cast(substr(DtCriacao, 12, 2) as int) as dtHora
from transacoes
where DtCriacao < '2026-01-23'),

tb_agg_transacao as (
select IdCliente,
       max(julianday('2026-01-23') - julianday(dtCriacao)) as idadeDias,
       count(DISTINCT dtDia) as qtdeAtivacaoVida,
       count(DISTINCT case when dtDia >= date('2026-01-23', '-7 day') then DtDia end) as qtdeAtivacaoD7,
       count(DISTINCT case when dtDia > date('2026-01-23', '-14 day') then DtDia end) as qtdeAtivacaoD14,
       count(DISTINCT case when dtDia > date('2026-01-23', '-28 day') then DtDia end) as qtdeAtivacaoD28,
       count(DISTINCT case when dtDia > date('2026-01-23', '-56 day') then DtDia end) as qtdeAtivacaoD56,

       count(DISTINCT IdTransacao) as qtdeTransacaoVida,
       count(DISTINCT case when dtDia >= date('2026-01-23', '-7 day') then IdTransacao end) as qtdeTransacaoD7,
       count(DISTINCT case when dtDia > date('2026-01-23', '-14 day') then IdTransacao end) as qtdeTransacaoD14,
       count(DISTINCT case when dtDia > date('2026-01-23', '-28 day') then IdTransacao end) as qtdeTransacaoD28,
       count(DISTINCT case when dtDia > date('2026-01-23', '-56 day') then IdTransacao end) as qtdeTransacaoD56,

       sum(case when qtdePontos is not null then qtdePontos else 0 end) as saldoVida,
       sum(DISTINCT case when dtDia >= date('2026-01-23', '-7 day') then qtdePontos else 0 end) as saldoD7,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-14 day') then qtdePontos else 0 end) as qsaldoD14,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-28 day') then qtdePontos else 0 end) as saldoD28,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-56 day') then qtdePontos else 0 end) as saldoD56,

       sum(case when qtdePontos > 0 then qtdePontos else 0 end) as qtdePontosPosVida,
       sum(DISTINCT case when dtDia >= date('2026-01-23', '-7 day') and qtdePontos > 0 then qtdePontos else 0 end) as qtdePontosPosD7,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-14 day') and qtdePontos > 0 then qtdePontos else 0 end) as qtdePontosPosD14,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-28 day') and qtdePontos > 0 then qtdePontos else 0 end) as qtdePontosPosD28,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-56 day') and qtdePontos > 0 then qtdePontos else 0 end) as qtdePontosPosD56,

       sum(case when qtdePontos < 0 then qtdePontos else 0 end) as qtdePontosNegVida,
       sum(DISTINCT case when dtDia >= date('2026-01-23', '-7 day') and qtdePontos < 0 then qtdePontos else 0 end) as qtdePontosNegD7,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-14 day') and qtdePontos < 0 then qtdePontos else 0 end) as qtdePontosNegD14,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-28 day') and qtdePontos < 0 then qtdePontos else 0 end) as qtdePontosNegD28,
       sum(DISTINCT case when dtDia > date('2026-01-23', '-56 day') and qtdePontos < 0 then qtdePontos else 0 end) as qtdePontosNegD56,

       count(case when dtHora BETWEEN 10 and 14 then IdTransacao end) as qtdeTransacaoManha,
       count(case when dtHora BETWEEN 15 and 21 then IdTransacao end) as qtdeTransacaoTarde,
       count(case when dtHora > 21 and dtHora < 10 then IdTransacao end) as qtdeTransacaoNoite,

       1. * count(case when dtHora BETWEEN 10 and 14 then IdTransacao end) / count(IdTransacao) as pctTransacaoManha,
       1. * count(case when dtHora BETWEEN 15 and 21 then IdTransacao end) / count(IdTransacao) as pctTransacaoTarde,
       1. * count(case when dtHora > 21 and dtHora < 10 then IdTransacao end) / count(IdTransacao) as pctTransacaoNoite
from tb_transacao
group by IdCliente),

tb_agg_calc as (
SELECT *,
    COALESCE(1. * qtdeTransacaoVida / NULLIF(qtdeAtivacaoVida, 0), 0) AS QtdeTransacaoDia,
    COALESCE(1. * qtdeTransacaoD7 / NULLIF(qtdeAtivacaoD7, 0), 0) AS QtdeTransacaoDiaD7,
    COALESCE(1. * qtdeTransacaoD14 / NULLIF(qtdeAtivacaoD14, 0), 0) AS QtdeTransacaoDiaD14,
    COALESCE(1. * qtdeTransacaoD28 / NULLIF(qtdeAtivacaoD28, 0), 0) AS QtdeTransacaoDiaD28,
    COALESCE(1. * qtdeTransacaoD56 / NULLIF(qtdeAtivacaoD56, 0), 0) AS QtdeTransacaoDiaD56,
    
    COALESCE(1. * qtdeAtivacaoD28/28, 0) as pctAtivacaoMAU
FROM tb_agg_transacao),

tb_horas_dia as (
select IdCliente,
       dtDia,
       (max(julianday(DtCriacao)) - min(julianday(DtCriacao))) * 24 as Duracao

from tb_transacao
group by IdCliente, dtDia),

tb_hora_cliente as (
select IdCliente,
       sum(Duracao) as qtdeHorasVida,
       sum(case when dtDia >= date('2026-01-23', '-7 day') then Duracao else 0 end) as qtdeHorasD7,
       sum(case when dtDia >= date('2026-01-23', '-14 day') then Duracao else 0 end) as qtdeHorasD14,
       sum(case when dtDia >= date('2026-01-23', '-28 day') then Duracao else 0 end) as qtdeHorasD28,
       sum(case when dtDia >= date('2026-01-23', '-56 day') then Duracao else 0 end) as qtdeHorasD56
from tb_horas_dia
group by IdCliente),

tb_lag_dia as (
select IdCliente,
       dtDia,
       lag(dtDia) over (PARTITION by idCliente order by dtDia) as lagDia
from tb_horas_dia),

tb_intervalo_dias as (
select IdCliente,
       avg(julianday(dtDia) - julianday(lagDia)) as avgIntervaloDiasVida,
       avg(case when dtDia >= date('2026-01-23', '-28 day') then julianday(dtDia) - julianday(lagDia) end) as avgIntervaloDias28
from tb_lag_dia
group by IdCliente),

tb_share_produtos as (
select idCliente,
       1. * count(case when descNomeProduto = 'ChatMessage' then t1.IdTransacao end) / count(t1.IdTransacao) as qteChatMessage,
       1. * count(case when descNomeProduto = 'Airflow Lover' then t1.IdTransacao end) / count(t1.IdTransacao) as qteAirflowLover,
       1. * count(case when descNomeProduto = 'R Lover' then t1.IdTransacao end) / count(t1.IdTransacao) as qteRLover,
       1. * count(case when descNomeProduto = 'Resgatar Ponei' then t1.IdTransacao end) / count(t1.IdTransacao) as qteResgatarPonei,
       1. * count(case when descNomeProduto = 'Lista de presença' then t1.IdTransacao end) / count(t1.IdTransacao) as qteListadePresenca,
       1. * count(case when descNomeProduto = 'Presença Streak' then t1.IdTransacao end) / count(t1.IdTransacao) as qtePresencaStreak,
       1. * count(case when descNomeProduto = 'Troca de Pontos StreamElements' then t1.IdTransacao end) / count(t1.IdTransacao) as qteReembolsoStreamElements,
       1. * count(case when descNomeProduto = 'rpg' then t1.IdTransacao end) / count(t1.IdTransacao) as qteRPG,
       1. * count(case when descNomeProduto = 'churn_model' then t1.IdTransacao end) / count(t1.IdTransacao) as qteChurnModel
from tb_transacao as t1
left join transacao_produto as t2
on t1.IdTransacao = t2.IdTransacao
left join produtos as t3
on t2.IdProduto = t3.IdProduto
group by idCliente),


tb_join as (
select t1.*,
       t2.qtdeHorasVida,
       t2.qtdeHorasD7,
       t2.qtdeHorasD14,
       t2.qtdeHorasD28,
       t2.qtdeHorasD56,
       t3.avgIntervaloDiasVida,
       t3.avgIntervaloDias28, 
       t4.qteChatMessage,
       t4.qteAirflowLover,
       t4.qteRLover,
       t4.qteResgatarPonei,
       t4.qteListadePresenca,
       t4.qtePresencaStreak,
       t4.qteReembolsoStreamElements,
       t4.qteRPG,
       t4.qteChurnModel
from tb_agg_calc as t1
left join tb_hora_cliente as t2
on t1.IdCliente = t2.IdCliente
left join tb_intervalo_dias as t3
on t1.IdCliente = t3.IdCliente
left join tb_share_produtos as t4
on t1.idCliente = t4.idCliente)

select date('2026-01-23', '-1 day') as dtRef,
       *
from tb_join
