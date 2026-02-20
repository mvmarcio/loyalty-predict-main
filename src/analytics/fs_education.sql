with tb_usuario_cursos as (
select idUsuario,
       descSlugCurso,
       count(descSlugCursoEpisodio) as qtdeEps
from cursos_episodios_completos
where dtCriacao < '2026-02-17'
group by idUsuario, descSlugCurso),

tb_cursos_total_eps as (
select descSlugCurso,
       count(descEpisodio) as qtdeTotalEps
from cursos_episodios
group by descSlugCurso),

tb_pct_cursos as (
select t1.idUsuario,
       t1.descSlugCurso,
       1. * t1.qtdeEps / t2.qtdeTotalEps as pctCursoCompleto
from tb_usuario_cursos as t1
left join tb_cursos_total_eps as t2
on t1.descSlugCurso = t2.descSlugCurso
),

tb_pct_cursos_pivot as (
select idUsuario,
sum(case when pctCursoCompleto = 1 then 1 else 0 end) as qtdeCursosCompletos,
sum(case when pctCursoCompleto > 0 and pctCursoCompleto < 1 then 1 else 0 end) as qtdeCursosIncompletos,

sum(case when descSlugCurso = 'carreira' then pctCursoCompleto else 0 end) as  carreira,
sum(case when descSlugCurso = 'coleta-dados-2024' then pctCursoCompleto else 0 end) as coletaDados2024,
sum(case when descSlugCurso = 'ds-databricks-2024' then pctCursoCompleto else 0 end) as dsDatabricks2024,
sum(case when descSlugCurso = 'ds-pontos-2024' then pctCursoCompleto else 0 end) as dsPontos2024,
sum(case when descSlugCurso = 'estatistica-2024' then pctCursoCompleto else 0 end) as estatistica2024,
sum(case when descSlugCurso = 'estatistica-2025' then pctCursoCompleto else 0 end) as estatistica2025,
sum(case when descSlugCurso = 'github-2024' then pctCursoCompleto else 0 end) as github2024,
sum(case when descSlugCurso = 'github-2025' then pctCursoCompleto else 0 end) as github2025,
sum(case when descSlugCurso = 'ia-canal-2025' then pctCursoCompleto else 0 end) as iaCanal2025,
sum(case when descSlugCurso = 'lago-mago-2024' then pctCursoCompleto else 0 end) as lagoMago2024,
sum(case when descSlugCurso = 'loyalty-predict-2025' then pctCursoCompleto else 0 end) as loyaltyPredict2025,
sum(case when descSlugCurso = 'machine-learning-2025' then pctCursoCompleto else 0 end) as machineLearning2025,
sum(case when descSlugCurso = 'matchmaking-trampar-de-casa-2024' then pctCursoCompleto else 0 end) as matchMakingTrampardeCasa2024,
sum(case when descSlugCurso = 'ml-2024' then pctCursoCompleto else 0 end) as ml2024,
sum(case when descSlugCurso = 'mlflow-2025' then pctCursoCompleto else 0 end) as mlFlow2025,
sum(case when descSlugCurso = 'nekt-2025' then pctCursoCompleto else 0 end) as nekt2025,
sum(case when descSlugCurso = 'pandas-2024' then pctCursoCompleto else 0 end) as pandas2024,
sum(case when descSlugCurso = 'pandas-2025' then pctCursoCompleto else 0 end) as pandas2025,
sum(case when descSlugCurso = 'python-2024' then pctCursoCompleto else 0 end) as python2024,
sum(case when descSlugCurso = 'python-2025' then pctCursoCompleto else 0 end) as python2025,
sum(case when descSlugCurso = 'speed-f1' then pctCursoCompleto else 0 end) as speedf1,
sum(case when descSlugCurso = 'sql-2020' then pctCursoCompleto else 0 end) as sql2020,
sum(case when descSlugCurso = 'sql-2025' then pctCursoCompleto else 0 end) as sql2025,
sum(case when descSlugCurso = 'streamlit-2025' then pctCursoCompleto else 0 end)  streamlit2025,
sum(case when descSlugCurso = 'trampar-lakehouse-2024' then pctCursoCompleto else 0 end) as tramparLakehouse2024,
sum(case when descSlugCurso = 'tse-analytics-2024' then pctCursoCompleto else 0 end) tseAnalytics2024 
from tb_pct_cursos 
group by idUsuario),

tb_atividade as (
select idUsuario,
       idRecompensa as descAtividade,
       max(dtRecompensa) as dtCriacao
from recompensas_usuarios
where dtRecompensa < '2026-02-17'
group by idUsuario

UNION ALL

SELECT idUsuario,
       descNomeHabilidade as descAtividade,
       max(dtCriacao) as dtCriacao
from habilidades_usuarios
where dtCriacao < '2026-02-17'
group by idUsuario

UNION ALL

select idUsuario,
       descSlugCurso as descAtividade,
       max(dtCriacao) as dtCriacao
from cursos_episodios_completos
where dtCriacao < '2026-02-17'
group by idUsuario
),

tb_ultima_atividade as (
select idUsuario,
       min(julianday('2026-02-18') - julianday(dtCriacao)) as qtdeDiasUltimaAtividade
from tb_atividade
group by idUsuario),

tb_join as (
select t3.idTMWCliente as idCliente,
       t1.qtdeCursosCompletos,
       t1.qtdeCursosIncompletos,
       t1.carreira,
       t1.coletaDados2024,
       t1.dsDatabricks2024,
       t1.dsPontos2024,
       t1.estatistica2024,
       t1.estatistica2025,
       t1.github2024,
       t1.github2025,
       t1.iaCanal2025,
       t1.lagoMago2024,
       t1.loyaltyPredict2025,
    t1.machineLearning2025,
    t1.matchMakingTrampardeCasa2024,
    t1.ml2024,
    t1.mlFlow2025,
    t1.nekt2025,
    t1.pandas2024,
    t1.pandas2025,
    t1.python2024,
    t1.python2025,
    t1.speedf1,
    t1.sql2020,
    t1.sql2025,
    t1.streamlit2025,
    t1.tramparLakehouse2024,
    t1.tseAnalytics2024,
       t2.qtdeDiasUltimaAtividade
from tb_pct_cursos_pivot as t1
left join tb_ultima_atividade as t2
on t1.idUsuario = t2.idUsuario
inner join usuarios_tmw as t3
on t1.idUsuario = t3.idUsuario)

select date('2026-02-18', '-1 day') as dtRef,
       *
from tb_join