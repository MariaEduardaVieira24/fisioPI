-- Script de migração para ajustar o modelo de dados
-- Executar este script no banco de dados antes de iniciar a aplicação refatorada

-- 1. Remover a coluna paciente_id da tabela registros_medicao
ALTER TABLE registros_medicao DROP COLUMN IF EXISTS paciente_id;

-- 2. Tornar a coluna consulta_id obrigatória (NOT NULL)
ALTER TABLE registros_medicao ALTER COLUMN consulta_id SET NOT NULL;

-- 3. Adicionar constraint UNIQUE para garantir 1 medição por consulta
ALTER TABLE registros_medicao ADD CONSTRAINT uk_consulta_medicao UNIQUE (consulta_id);

-- 4. Adicionar índice para melhorar performance nas consultas
CREATE INDEX IF NOT EXISTS idx_consulta_paciente ON consultas(paciente_id);
CREATE INDEX IF NOT EXISTS idx_medicao_consulta ON registros_medicao(consulta_id);

-- Observação: Se houver dados existentes que violem essas constraints,
-- será necessário limpar ou ajustar os dados antes de executar este script.
