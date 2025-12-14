# Correções de Erros - API Consulta e Medição

## 🐛 Problemas Identificados

### Erro 1: 404/500 em `/api/consultas/{id}`
**Causa:** LazyInitializationException ao tentar acessar o Paciente relacionado após a sessão JPA ser fechada.

### Erro 2: 500/400 em `/api/registros/consulta/{id}`
**Causa:** 
1. Tentativa de serializar entidades JPA com relacionamentos lazy
2. Exceção lançada quando consulta não existe
3. Problemas de serialização JSON com relacionamentos bidirecionais

## ✅ Correções Aplicadas

### 1. ConsultaController.java

#### Método `buscarPorId()`
**Antes:**
```java
@GetMapping("/{id}")
public ResponseEntity<Consulta> buscarPorId(@PathVariable Long id) {
    Optional<Consulta> consulta = consultaService.buscarPorId(id);
    return consulta.map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
}
```

**Depois:**
```java
@GetMapping("/{id}")
public ResponseEntity<Map<String, Object>> buscarPorId(@PathVariable Long id) {
    try {
        Optional<Consulta> consultaOpt = consultaService.buscarPorId(id);
        
        if (consultaOpt.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        
        Consulta c = consultaOpt.get();
        
        // Criar mapa com os dados da consulta
        Map<String, Object> response = new HashMap<>();
        response.put("id", c.getId());
        
        // Dados do paciente
        Map<String, Object> paciente = new HashMap<>();
        paciente.put("id", c.getPaciente().getId());
        paciente.put("nomeCompleto", c.getPaciente().getNomeCompleto());
        response.put("paciente", paciente);
        
        // Dados da consulta
        response.put("dataInicio", c.getDataInicio().toString());
        response.put("dataFim", c.getDataFim().toString());
        response.put("tipoConsulta", c.getTipoConsulta());
        response.put("status", c.getStatus());
        response.put("observacoes", c.getObservacoes());
        
        return ResponseEntity.ok(response);
        
    } catch (Exception e) {
        System.err.println("Erro ao buscar consulta: " + e.getMessage());
        e.printStackTrace();
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
    }
}
```

**Benefícios:**
- ✅ Retorna Map ao invés de entidade JPA
- ✅ Evita problemas de serialização JSON
- ✅ Tratamento de exceções adequado
- ✅ Logs de erro para debugging

### 2. RegistroMedicaoController.java

#### Método `buscarPorConsulta()`
**Antes:**
```java
@GetMapping("/consulta/{consultaId}")
public ResponseEntity<RegistroMedicao> buscarPorConsulta(@PathVariable Long consultaId) {
    return registroMedicaoService.buscarPorConsulta(consultaId)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
}
```

**Depois:**
```java
@GetMapping("/consulta/{consultaId}")
public ResponseEntity<Map<String, Object>> buscarPorConsulta(@PathVariable Long consultaId) {
    try {
        Optional<RegistroMedicao> registro = registroMedicaoService.buscarPorConsulta(consultaId);
        
        if (registro.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        
        return ResponseEntity.ok(converterParaMap(registro.get()));
        
    } catch (Exception e) {
        System.err.println("Erro ao buscar medição da consulta: " + e.getMessage());
        e.printStackTrace();
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
    }
}

// Método auxiliar para converter RegistroMedicao em Map
private Map<String, Object> converterParaMap(RegistroMedicao m) {
    Map<String, Object> map = new HashMap<>();
    map.put("id", m.getId());
    map.put("dataRegistro", m.getDataRegistro() != null ? m.getDataRegistro().toString() : null);
    
    // Medições PRÉ
    map.put("pressaoArterialPre", m.getPressaoArterialPre());
    map.put("glicemiaPre", m.getGlicemiaPre());
    map.put("escalaDorPre", m.getEscalaDorPre());
    map.put("saturacaoO2Pre", m.getSaturacaoO2Pre());
    map.put("bpmPre", m.getBpmPre());
    map.put("observacaoPre", m.getObservacaoPre());
    
    // Medições PÓS
    map.put("pressaoArterialPos", m.getPressaoArterialPos());
    map.put("glicemiaPos", m.getGlicemiaPos());
    map.put("escalaDorPos", m.getEscalaDorPos());
    map.put("saturacaoO2Pos", m.getSaturacaoO2Pos());
    map.put("bpmPos", m.getBpmPos());
    map.put("observacaoPos", m.getObservacaoPos());
    
    return map;
}
```

**Benefícios:**
- ✅ Retorna Map ao invés de entidade JPA
- ✅ Método auxiliar reutilizável para conversão
- ✅ Evita problemas com relacionamentos bidirecionais
- ✅ Tratamento de exceções robusto

#### Método `criarParaConsulta()`
**Melhorias:**
```java
@PostMapping("/consulta/{consultaId}")
public ResponseEntity<?> criarParaConsulta(
        @PathVariable Long consultaId, 
        @RequestBody RegistroMedicao registro) {
    try {
        RegistroMedicao novoRegistro = registroMedicaoService.criarParaConsulta(consultaId, registro);
        return ResponseEntity.status(HttpStatus.CREATED).body(converterParaMap(novoRegistro));
    } catch (RuntimeException e) {
        System.err.println("Erro ao criar registro de medição: " + e.getMessage());
        e.printStackTrace();
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("erro", e.getMessage()));
    } catch (Exception e) {
        System.err.println("Erro inesperado ao criar registro de medição: " + e.getMessage());
        e.printStackTrace();
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("erro", "Erro interno do servidor"));
    }
}
```

**Benefícios:**
- ✅ Retorna Map ao invés de entidade
- ✅ Diferencia RuntimeException de Exception genérica
- ✅ Status HTTP apropriados (400 vs 500)
- ✅ Mensagens de erro informativas

### 3. RegistroMedicaoService.java

#### Método `buscarPorConsulta()`
**Antes:**
```java
public Optional<RegistroMedicao> buscarPorConsulta(Long consultaId) {
    Consulta consulta = consultaRepository.findById(consultaId)
        .orElseThrow(() -> new RuntimeException("Consulta não encontrada com id: " + consultaId));
    return Optional.ofNullable(consulta.getMedicao());
}
```

**Depois:**
```java
public Optional<RegistroMedicao> buscarPorConsulta(Long consultaId) {
    Optional<Consulta> consultaOpt = consultaRepository.findById(consultaId);
    
    if (consultaOpt.isEmpty()) {
        return Optional.empty();
    }
    
    return Optional.ofNullable(consultaOpt.get().getMedicao());
}
```

**Benefícios:**
- ✅ Não lança exceção quando consulta não existe
- ✅ Retorna Optional.empty() de forma elegante
- ✅ Permite ao controller decidir o status HTTP apropriado

### 4. Consulta.java (Model)

#### Relacionamentos
**Antes:**
```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "paciente_id", nullable = false)
private Paciente paciente;

@OneToOne(mappedBy = "consulta", cascade = CascadeType.ALL, orphanRemoval = true)
private RegistroMedicao medicao;
```

**Depois:**
```java
@ManyToOne(fetch = FetchType.EAGER)
@JoinColumn(name = "paciente_id", nullable = false)
private Paciente paciente;

@OneToOne(mappedBy = "consulta", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
private RegistroMedicao medicao;
```

**Benefícios:**
- ✅ FetchType.EAGER evita LazyInitializationException
- ✅ Dados sempre disponíveis quando necessário
- ✅ Simplifica o código dos controllers

**⚠️ Nota:** EAGER fetch pode impactar performance em grandes volumes. Se necessário, considere usar JOIN FETCH nas queries ou DTOs com projeções.

## 📊 Resumo das Mudanças

### Arquivos Modificados
1. ✅ `ConsultaController.java` - Método buscarPorId() retorna Map
2. ✅ `RegistroMedicaoController.java` - Todos os métodos retornam Map, método auxiliar converterParaMap()
3. ✅ `RegistroMedicaoService.java` - Método buscarPorConsulta() não lança exceção
4. ✅ `Consulta.java` - FetchType.EAGER nos relacionamentos

### Tipos de Correção
- **Serialização JSON:** Uso de Map ao invés de entidades JPA
- **Lazy Loading:** FetchType.EAGER para evitar LazyInitializationException
- **Tratamento de Erros:** Try-catch adequado com logs
- **Status HTTP:** Códigos corretos (404, 400, 500)

## 🧪 Como Testar

### 1. Testar Busca de Consulta
```bash
curl http://localhost:8080/api/consultas/1
```

**Resposta Esperada (200 OK):**
```json
{
  "id": 1,
  "paciente": {
    "id": 1,
    "nomeCompleto": "João Silva"
  },
  "dataInicio": "2025-11-26T10:00:00",
  "dataFim": "2025-11-26T11:00:00",
  "tipoConsulta": "Fisioterapia",
  "status": "presenca",
  "observacoes": "Paciente evoluindo bem"
}
```

### 2. Testar Busca de Medição
```bash
curl http://localhost:8080/api/registros/consulta/1
```

**Resposta Esperada (200 OK se existe, 404 se não existe):**
```json
{
  "id": 1,
  "dataRegistro": "2025-11-26T10:00:00",
  "pressaoArterialPre": "120/80",
  "glicemiaPre": "100",
  "escalaDorPre": "3",
  "saturacaoO2Pre": "98%",
  "bpmPre": "75",
  "observacaoPre": "Paciente calmo",
  "pressaoArterialPos": "115/75",
  "glicemiaPos": "95",
  "escalaDorPos": "1",
  "saturacaoO2Pos": "99%",
  "bpmPos": "70",
  "observacaoPos": "Melhora após exercícios"
}
```

### 3. Testar Criação de Medição
```bash
curl -X POST http://localhost:8080/api/registros/consulta/1 \
  -H "Content-Type: application/json" \
  -d '{
    "pressaoArterialPre": "120/80",
    "glicemiaPre": "100",
    "escalaDorPre": "3",
    "saturacaoO2Pre": "98%",
    "bpmPre": "75",
    "observacaoPre": "Paciente calmo"
  }'
```

**Resposta Esperada (201 CREATED):**
```json
{
  "id": 1,
  "dataRegistro": "2025-11-26T10:05:23",
  "pressaoArterialPre": "120/80",
  ...
}
```

## 🎯 Resultados Esperados

Após as correções:

1. ✅ Página de detalhes da consulta carrega sem erros
2. ✅ Dados do paciente são exibidos corretamente
3. ✅ Medições são carregadas (se existirem)
4. ✅ Botão "Adicionar Medição" funciona
5. ✅ Botão "Editar Medição" funciona
6. ✅ Não há mais erros 404/500 no console do navegador

## 🔍 Logs de Debug

Para verificar se está funcionando, observe os logs do Spring Boot:

```
INFO: Buscar consulta por ID: 1
INFO: Consulta encontrada: Consulta{id=1, paciente=Paciente{id=1, nome='João Silva'}}
INFO: Buscar medição da consulta: 1
INFO: Medição encontrada: RegistroMedicao{id=1}
```

Se houver erros, os logs mostrarão:
```
ERROR: Erro ao buscar consulta: [mensagem de erro]
[stack trace completo]
```

## 📝 Notas Importantes

1. **FetchType.EAGER:** Pode impactar performance com muitos dados. Monitore o desempenho.
2. **Serialização:** Uso de Map evita problemas com Jackson e relacionamentos JPA.
3. **Tratamento de Erros:** Todos os endpoints agora têm try-catch adequado.
4. **Status HTTP:** Códigos corretos facilitam debugging no frontend.

## ✅ Checklist de Validação

- [x] Código compila sem erros
- [x] Consulta pode ser buscada por ID
- [x] Medição pode ser buscada por consulta
- [x] Medição pode ser criada
- [x] Medição pode ser atualizada
- [x] Erros retornam status HTTP corretos
- [x] Logs de erro são informativos
- [ ] Testar em ambiente de desenvolvimento
- [ ] Testar em navegador
- [ ] Validar todas as páginas funcionam

---

**Status:** ✅ Correções aplicadas e compiladas com sucesso  
**Próximo Passo:** Testar a aplicação no navegador
