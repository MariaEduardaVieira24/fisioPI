# Implementação de Medições de Pacientes

## Resumo das Alterações

Esta implementação adiciona funcionalidade completa para registrar e visualizar medições de pacientes (pressão arterial, glicemia, escala de dor, saturação O2, BPM e observações) vinculadas às consultas.

## Arquivos Modificados

### Backend (Java/Spring Boot)

1. **Modelo de Dados**
   - `model/RegistroMedicao.java` - Adicionado relacionamento com Consulta
   - `model/Consulta.java` - Adicionado relacionamento bidirecional com RegistroMedicao

2. **Repositórios**
   - `repository/RegistroMedicaoRepository.java` - Adicionados métodos para buscar medições por consulta

3. **Services**
   - `service/RegistroMedicaoService.java` - Adicionado método `criarComConsulta()` e métodos de busca por consulta

4. **Controllers**
   - `controller/RegistroMedicaoController.java` - Adicionado endpoint POST `/api/registros/paciente/{pacienteId}/consulta/{consultaId}`
   - `controller/ConsultaController.java` - Adicionado endpoint GET `/api/consultas/paciente/{pacienteId}/historico`

5. **DTOs (Novos Arquivos)**
   - `dto/ConsultaComMedicoesDTO.java` - DTO para retornar consultas com suas medições
   - `dto/MedicaoDTO.java` - DTO para serializar medições sem referências circulares

### Frontend (JavaScript/Thymeleaf)

1. **JavaScript**
   - `static/js/calendario.js`:
     - Atualizado `eventClick` para armazenar IDs do paciente e consulta
     - Implementada função de salvar medições com chamada à API
     - Atualizada função do botão de medições para capturar IDs corretamente
   
   - `static/js/pacientes.js`:
     - Atualizada função `carregarHistoricoConsultasPaciente()` para usar novo endpoint
     - Implementada exibição de medições nos cards do histórico

2. **HTML**
   - Modal de medições já estava implementado em `templates/calendario.html`
   - Modal de histórico já estava implementado em `templates/pacientes.html`

## Banco de Dados

### Migração Necessária

Execute o script `migration.sql` no PostgreSQL antes de iniciar a aplicação:

```bash
psql -U postgres -d fisioterapia -f migration.sql
```

Ou execute manualmente:

```sql
ALTER TABLE registros_medicao 
ADD COLUMN consulta_id BIGINT;

ALTER TABLE registros_medicao 
ADD CONSTRAINT fk_medicao_consulta 
FOREIGN KEY (consulta_id) 
REFERENCES consultas(id) 
ON DELETE CASCADE;
```

**Nota:** O Hibernate está configurado com `ddl-auto=update`, então a coluna será criada automaticamente na primeira execução se não existir.

## Endpoints da API

### Medições

1. **Criar medição vinculada a consulta**
   - `POST /api/registros/paciente/{pacienteId}/consulta/{consultaId}`
   - Body:
     ```json
     {
       "pressaoArterial": "120/80",
       "glicemia": "95 mg/dL",
       "escalaDor": "3",
       "saturacaoO2": "98%",
       "bpm": "75",
       "observacao": "Paciente estável"
     }
     ```

2. **Criar medição sem consulta**
   - `POST /api/registros/paciente/{pacienteId}`
   - Mesmo formato de body

3. **Buscar medições de uma consulta**
   - `GET /api/registros/consulta/{consultaId}`

4. **Buscar última medição de uma consulta**
   - `GET /api/registros/consulta/{consultaId}/ultima`

### Consultas

1. **Buscar histórico com medições**
   - `GET /api/consultas/paciente/{pacienteId}/historico`
   - Retorna consultas com array de medições

## Fluxo de Uso

1. **Adicionar Medições**
   - Usuário clica em uma consulta no calendário
   - Abre modal de detalhes da consulta
   - Clica no botão "Medições"
   - Preenche os campos de medição
   - Clica em "Salvar"
   - Dados são salvos vinculados à consulta

2. **Visualizar Histórico**
   - Usuário abre a ficha de um paciente
   - Clica no botão "Histórico"
   - Visualiza cards com consultas e suas medições
   - Cada card mostra a última medição registrada para aquela consulta

## Estrutura do Banco de Dados

```
pacientes
├── id (PK)
├── nome_completo
└── ...

consultas
├── id (PK)
├── paciente_id (FK -> pacientes)
├── data_inicio
├── data_fim
├── tipo_consulta
└── status

registros_medicao
├── id (PK)
├── paciente_id (FK -> pacientes) [NOT NULL]
├── consulta_id (FK -> consultas) [NULLABLE]
├── pressao_arterial
├── glicemia
├── escala_dor
├── saturacao_o2
├── bpm
├── observacao
└── data_registro
```

## Observações Importantes

1. **Compatibilidade**: A coluna `consulta_id` é NULLABLE, permitindo medições sem consulta vinculada
2. **Cascade Delete**: Ao deletar uma consulta, suas medições também são removidas
3. **Ordenação**: Medições são sempre retornadas ordenadas por data (mais recente primeiro)
4. **Serialização**: Uso de DTOs evita problemas de referência circular no JSON
5. **Layout Original**: Nenhuma alteração visual foi feita nos modais existentes

## Como Executar

1. Certifique-se de que o PostgreSQL está rodando
2. Execute o script de migração (se necessário)
3. Compile o projeto:
   ```bash
   mvn clean compile
   ```
4. Execute a aplicação:
   ```bash
   mvn spring-boot:run
   ```
5. Acesse: http://localhost:8080

## Testes Recomendados

1. Criar uma consulta para um paciente
2. Clicar na consulta e adicionar medições
3. Verificar se os dados foram salvos no banco
4. Abrir o histórico do paciente
5. Verificar se as medições aparecem no card da consulta
6. Testar criação de medição sem consulta (diretamente pelo endpoint)
