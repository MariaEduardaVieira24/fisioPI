# Refatoração da Aplicação Fisioterapia-Imepac

## 📋 Resumo das Mudanças

Esta refatoração foi realizada para garantir o fluxo correto de dados na aplicação: **1 Paciente → N Consultas → 1 Medição por Consulta**.

## 🔄 Modelo de Dados Refatorado

### Antes (Problemático)
```
Paciente (1) ──────────── (N) Consulta
    │                           │
    │                           │
    └────── (N) RegistroMedicao (N) ──┘
```

**Problemas:**
- RegistroMedicao tinha relacionamento com Paciente E Consulta
- Permitia múltiplas medições por consulta
- Permitia medições sem consulta associada

### Depois (Correto)
```
Paciente (1) ──────────── (N) Consulta (1) ──────────── (1) RegistroMedicao
```

**Vantagens:**
- Fluxo linear e claro
- 1 medição única por consulta (relacionamento OneToOne)
- Medição sempre vinculada a uma consulta
- Acesso às medições através do paciente → consultas → medição

## 📝 Mudanças no Código

### 1. Entidades (Models)

#### Paciente.java
- **Removido:** Relacionamento `@OneToMany` com `RegistroMedicao`
- **Mantido:** Relacionamento `@OneToMany` com `Consulta`

#### Consulta.java
- **Alterado:** Relacionamento com `RegistroMedicao` de `@OneToMany` para `@OneToOne`
- **Método:** `getMedicao()` ao invés de `getMedicoes()`

#### RegistroMedicao.java
- **Removido:** Relacionamento `@ManyToOne` com `Paciente`
- **Alterado:** Relacionamento com `Consulta` para `@OneToOne` com constraint `unique = true`
- **Obrigatório:** Campo `consulta_id` agora é `nullable = false`

### 2. Repositories

#### RegistroMedicaoRepository.java
- **Removidos:** Métodos relacionados a busca por paciente
- **Simplificado:** Apenas método `findByConsultaId()` para buscar a medição única de uma consulta

#### ConsultaRepository.java
- **Adicionado:** Método `findByPacienteIdOrderByDataInicioDesc()` para ordenação

### 3. Services

#### RegistroMedicaoService.java
- **Removido:** Método `criar(Long pacienteId, ...)`
- **Adicionado:** Método `criarParaConsulta(Long consultaId, ...)` com validação de medição única
- **Refatorado:** Método `buscarPorPaciente()` agora busca através das consultas do paciente
- **Simplificado:** Método `buscarPorConsulta()` retorna `Optional<RegistroMedicao>` ao invés de lista

### 4. Controllers

#### RegistroMedicaoController.java
- **Removido:** Endpoint `POST /api/registros/paciente/{pacienteId}`
- **Mantido:** Endpoint `POST /api/registros/consulta/{consultaId}` para criar medição
- **Alterado:** Endpoint `GET /api/registros/consulta/{consultaId}` retorna medição única

#### ConsultaController.java
- **Ajustado:** Método `buscarHistoricoComMedicoes()` para usar `getMedicao()` ao invés de `getMedicoes()`

#### ViewController.java
- **Adicionado:** Rota `GET /pacientes/{id}` para página de detalhes do paciente
- **Adicionado:** Rota `GET /consultas/{id}` para página de detalhes da consulta

## 🎨 Novas Páginas e Melhorias de Layout

### 1. Página de Detalhes do Paciente (`detalhe-paciente.html`)

**URL:** `/pacientes/{id}`

**Funcionalidades:**
- Visualização completa dos dados do paciente
- Cards organizados com informações pessoais e médicas
- Badges visuais para condições (diabetes, hipertenso)
- Histórico de consultas com status colorido
- Navegação por breadcrumb
- Clique na consulta leva para a página de detalhes da consulta

**Design:**
- Layout em cards com sombras suaves
- Cores consistentes com o tema (azul #3788d8)
- Ícones Bootstrap para melhor visualização
- Responsivo e intuitivo

### 2. Página de Detalhes da Consulta (`detalhe-consulta.html`)

**URL:** `/consultas/{id}`

**Funcionalidades:**
- Visualização dos dados da consulta
- Gerenciamento completo da medição (criar/editar)
- Modal para adicionar ou editar medições PRÉ e PÓS
- Visualização organizada das medições em cards
- Navegação por breadcrumb com link para o paciente

**Design:**
- Seções separadas para medições PRÉ e PÓS com cores distintas
- Cards informativos para cada métrica
- Botões contextuais (criar medição / editar medição)
- Modal completo para entrada de dados

### 3. Melhorias na Página de Pacientes

**Mudanças:**
- Clique na linha da tabela agora navega para a página de detalhes do paciente
- Mantida a estética original
- Navegação mais intuitiva

### 4. Melhorias na Página de Calendário

**Mudanças:**
- Botão "Medições" no modal de detalhes da consulta agora navega para a página de detalhes da consulta
- Fluxo mais natural: Calendário → Consulta → Medições

## 🗄️ Migração do Banco de Dados

**Arquivo:** `migration.sql`

Execute este script SQL no banco de dados antes de iniciar a aplicação:

```sql
-- 1. Remover a coluna paciente_id da tabela registros_medicao
ALTER TABLE registros_medicao DROP COLUMN IF EXISTS paciente_id;

-- 2. Tornar a coluna consulta_id obrigatória (NOT NULL)
ALTER TABLE registros_medicao ALTER COLUMN consulta_id SET NOT NULL;

-- 3. Adicionar constraint UNIQUE para garantir 1 medição por consulta
ALTER TABLE registros_medicao ADD CONSTRAINT uk_consulta_medicao UNIQUE (consulta_id);

-- 4. Adicionar índice para melhorar performance nas consultas
CREATE INDEX IF NOT EXISTS idx_consulta_paciente ON consultas(paciente_id);
CREATE INDEX IF NOT EXISTS idx_medicao_consulta ON registros_medicao(consulta_id);
```

**⚠️ IMPORTANTE:** Se houver dados existentes que violem essas constraints (ex: múltiplas medições para a mesma consulta), será necessário limpar ou ajustar os dados antes de executar o script.

## 🚀 Como Executar

### Pré-requisitos
- Java 17 ou superior
- Maven 3.6+
- PostgreSQL (ou outro banco configurado no `application.properties`)

### Passos

1. **Executar o script de migração no banco de dados:**
   ```bash
   psql -U seu_usuario -d nome_do_banco -f migration.sql
   ```

2. **Compilar o projeto:**
   ```bash
   mvn clean compile
   ```

3. **Executar a aplicação:**
   ```bash
   mvn spring-boot:run
   ```

4. **Acessar a aplicação:**
   - URL: `http://localhost:8080`
   - Login: (conforme configurado no SecurityConfig)

## 📱 Fluxo de Navegação

### Fluxo Principal

1. **Página de Pacientes** (`/pacientes`)
   - Lista todos os pacientes
   - Clique em um paciente → vai para Detalhes do Paciente

2. **Detalhes do Paciente** (`/pacientes/{id}`)
   - Visualiza informações completas do paciente
   - Lista histórico de consultas
   - Clique em uma consulta → vai para Detalhes da Consulta

3. **Detalhes da Consulta** (`/consultas/{id}`)
   - Visualiza informações da consulta
   - Gerencia a medição única da consulta
   - Botão "Adicionar Medição" (se não existir)
   - Botão "Editar Medição" (se já existir)

### Fluxo Alternativo (Calendário)

1. **Calendário** (`/calendario`)
   - Visualiza consultas agendadas
   - Clique em uma consulta → abre modal de detalhes
   - Botão "Medições" → vai para Detalhes da Consulta

## 🎯 Benefícios da Refatoração

### 1. Integridade de Dados
- Garante que cada consulta tenha no máximo uma medição
- Elimina medições órfãs sem consulta associada
- Relacionamentos claros e bem definidos

### 2. Usabilidade
- Navegação intuitiva entre páginas
- Breadcrumbs para facilitar a localização
- Fluxo natural: Paciente → Consulta → Medição

### 3. Manutenibilidade
- Código mais limpo e organizado
- Menos complexidade nos relacionamentos
- Fácil de entender e expandir

### 4. Performance
- Índices adicionados para melhorar consultas
- Relacionamento OneToOne mais eficiente que OneToMany
- Menos joins necessários

## 📊 Estrutura de Arquivos

```
Fisioterapia-Imepac/
├── src/
│   └── main/
│       ├── java/com/adsimepac/fisioterapia/
│       │   ├── model/
│       │   │   ├── Paciente.java (refatorado)
│       │   │   ├── Consulta.java (refatorado)
│       │   │   └── RegistroMedicao.java (refatorado)
│       │   ├── repository/
│       │   │   ├── PacienteRepository.java
│       │   │   ├── ConsultaRepository.java (atualizado)
│       │   │   └── RegistroMedicaoRepository.java (refatorado)
│       │   ├── service/
│       │   │   ├── PacienteService.java
│       │   │   ├── ConsultaService.java
│       │   │   └── RegistroMedicaoService.java (refatorado)
│       │   └── controller/
│       │       ├── PacienteController.java
│       │       ├── ConsultaController.java (ajustado)
│       │       ├── RegistroMedicaoController.java (refatorado)
│       │       └── ViewController.java (novas rotas)
│       └── resources/
│           ├── templates/
│           │   ├── pacientes.html
│           │   ├── calendario.html
│           │   ├── detalhe-paciente.html (NOVO)
│           │   └── detalhe-consulta.html (NOVO)
│           └── static/
│               ├── css/
│               │   ├── aside.css
│               │   ├── pacientes.css
│               │   └── calendario.css
│               └── js/
│                   ├── pacientes.js (ajustado)
│                   └── calendario.js (ajustado)
├── migration.sql (NOVO)
└── README_REFATORACAO.md (NOVO)
```

## 🐛 Possíveis Problemas e Soluções

### 1. Erro ao executar migration.sql
**Problema:** Dados existentes violam as constraints

**Solução:**
```sql
-- Verificar medições duplicadas por consulta
SELECT consulta_id, COUNT(*) 
FROM registros_medicao 
GROUP BY consulta_id 
HAVING COUNT(*) > 1;

-- Manter apenas a medição mais recente de cada consulta
DELETE FROM registros_medicao 
WHERE id NOT IN (
  SELECT MAX(id) 
  FROM registros_medicao 
  GROUP BY consulta_id
);
```

### 2. Erro de compilação "target release: 17"
**Problema:** Java 17 não está instalado

**Solução:**
```bash
sudo apt install openjdk-17-jdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
```

### 3. Páginas novas não carregam
**Problema:** Templates não foram copiados para target/

**Solução:**
```bash
mvn clean compile
```

## 📞 Suporte

Para dúvidas ou problemas, consulte:
- Documentação do Spring Boot: https://spring.io/projects/spring-boot
- Documentação do JPA: https://spring.io/guides/gs/accessing-data-jpa/
- Bootstrap 5: https://getbootstrap.com/docs/5.3/

## ✅ Checklist de Verificação

Antes de colocar em produção, verifique:

- [ ] Script de migração executado com sucesso
- [ ] Aplicação compila sem erros
- [ ] Todas as páginas carregam corretamente
- [ ] Navegação entre páginas funciona
- [ ] Criação de medição funciona
- [ ] Edição de medição funciona
- [ ] Não é possível criar múltiplas medições para a mesma consulta
- [ ] Breadcrumbs funcionam corretamente
- [ ] Layout responsivo em diferentes tamanhos de tela

## 📅 Versão

**Versão da Refatoração:** 2.0  
**Data:** Novembro 2025  
**Autor:** Manus AI Agent

---

**Nota:** Esta refatoração mantém toda a funcionalidade existente enquanto corrige o fluxo de dados e melhora significativamente a experiência do usuário com novas páginas e navegação intuitiva.
