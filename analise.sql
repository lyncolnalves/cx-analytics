-- CX Analytics | Análise de atendimentos (dados simulados)
-- MySQL: selecione o schema do projeto no Workbench antes de executar.
-- Tabela: atendimentos
-- Campos usados: id_atendimento, id_atendente, data_atendimento, motivo,
-- status, tempo_minutos, nota_csat e nota_nps.

-- 1. Validação da base
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT id_atendimento) AS atendimentos_unicos,
    COUNT(DISTINCT id_atendente) AS atendentes_unicos,
    MIN(data_atendimento) AS primeira_data,
    MAX(data_atendimento) AS ultima_data,
    COUNT(nota_csat) AS respostas_csat,
    COUNT(nota_nps) AS respostas_nps
FROM atendimentos;

-- 2. Indicadores gerais da operação
-- CSAT: percentual de notas 4 ou 5 entre as respostas válidas (não nulas).
-- NPS: percentual de promotores (9-10) menos o de detratores (0-6).
SELECT
    COUNT(*) AS total_atendimentos,
    ROUND(100.0 * SUM(CASE WHEN status = 'Resolvido' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 2) AS taxa_resolucao_pct,
    ROUND(AVG(tempo_minutos), 2) AS tma_minutos,
    ROUND(100.0 * SUM(CASE WHEN nota_csat >= 4 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(nota_csat), 0), 2) AS csat_pct,
    ROUND(100.0 * (
        SUM(CASE WHEN nota_nps >= 9 THEN 1 ELSE 0 END)
        - SUM(CASE WHEN nota_nps <= 6 THEN 1 ELSE 0 END)
    ) / NULLIF(COUNT(nota_nps), 0), 2) AS nps
FROM atendimentos;

-- 3. Desempenho por motivo
SELECT
    motivo,
    COUNT(*) AS total_atendimentos,
    ROUND(AVG(tempo_minutos), 2) AS tma_minutos,
    ROUND(100.0 * SUM(CASE WHEN status = 'Resolvido' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 2) AS taxa_resolucao_pct,
    COUNT(nota_csat) AS respostas_csat,
    ROUND(100.0 * SUM(CASE WHEN nota_csat >= 4 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(nota_csat), 0), 2) AS csat_pct
FROM atendimentos
GROUP BY motivo
ORDER BY taxa_resolucao_pct ASC;

-- 4. Concentração de pendências por motivo
SELECT
    motivo,
    COUNT(*) AS total_pendentes,
    ROUND(100.0 * COUNT(*) / NULLIF(
        (SELECT COUNT(*) FROM atendimentos WHERE status = 'Pendente'), 0
    ), 2) AS participacao_pendencias_pct
FROM atendimentos
WHERE status = 'Pendente'
GROUP BY motivo
ORDER BY total_pendentes DESC;
