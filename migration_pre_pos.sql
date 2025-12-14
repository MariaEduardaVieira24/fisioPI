-- Script de migração para adicionar campos de medições PRÉ e PÓS
-- Execute este script no PostgreSQL antes de iniciar a aplicação

-- Remover colunas antigas se existirem
DO $$ 
BEGIN
    -- Remover coluna antiga pressao_arterial se existir
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'pressao_arterial'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN pressao_arterial;
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'glicemia'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN glicemia;
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'escala_dor'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN escala_dor;
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'saturacao_o2'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN saturacao_o2;
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'bpm'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN bpm;
    END IF;
    
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'observacao'
    ) THEN
        ALTER TABLE registros_medicao DROP COLUMN observacao;
    END IF;
END $$;

-- Adicionar colunas PRÉ se não existirem
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'pressao_arterial_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN pressao_arterial_pre VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'glicemia_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN glicemia_pre VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'escala_dor_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN escala_dor_pre VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'saturacao_o2_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN saturacao_o2_pre VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'bpm_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN bpm_pre VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'observacao_pre'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN observacao_pre TEXT;
    END IF;
END $$;

-- Adicionar colunas PÓS se não existirem
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'pressao_arterial_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN pressao_arterial_pos VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'glicemia_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN glicemia_pos VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'escala_dor_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN escala_dor_pos VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'saturacao_o2_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN saturacao_o2_pos VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'bpm_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN bpm_pos VARCHAR(50);
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'observacao_pos'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN observacao_pos TEXT;
    END IF;
END $$;

-- Adicionar coluna consulta_id se não existir
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'registros_medicao' AND column_name = 'consulta_id'
    ) THEN
        ALTER TABLE registros_medicao ADD COLUMN consulta_id BIGINT;
        
        -- Adicionar foreign key constraint
        ALTER TABLE registros_medicao 
        ADD CONSTRAINT fk_medicao_consulta 
        FOREIGN KEY (consulta_id) 
        REFERENCES consultas(id) 
        ON DELETE CASCADE;
        
        RAISE NOTICE 'Coluna consulta_id adicionada com sucesso!';
    END IF;
END $$;

-- Verificar estrutura final
SELECT 
    column_name, 
    data_type, 
    is_nullable
FROM 
    information_schema.columns
WHERE 
    table_name = 'registros_medicao'
ORDER BY 
    ordinal_position;
