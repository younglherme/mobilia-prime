# Mobília Prime — CRM Salesforce

Projeto final do programa Salesforce (Serratec / Leoo Academy). Implementação de um CRM para a **Mobília Prime**, empresa de móveis planejados, cobrindo todo o ciclo: captação de leads, projeto por ambiente, venda, entrega e garantia.

## Funcionalidades

- **Gestão de leads** com filas de atribuição e Home personalizada por perfil
- **Ambientes do projeto** (`Ambiente__c`) vinculados à oportunidade: tipo, área, material, móvel principal, valor e aprovação do cliente
- **Garantias** (`Garantia__c`) com prazo, cobertura, status e visualização de garantias vencendo
- **Automação com Flows**
  - Oportunidade ganha → cria Entrega e Garantia automaticamente
  - Expiração automática de garantias
  - Alerta de casos parados há 3 dias
- **Relatórios e painéis** para vendas e pós-venda

## Desenvolvimento (Apex e LWC)

| Componente | Tipo | Descrição |
|---|---|---|
| `AmbienteTrigger` | Apex Trigger | ✏️ Regra aplicada aos ambientes da oportunidade |
| `AmbienteTriggerHandler` | Apex Class | Lógica da trigger separada no padrão Trigger Handler |
| `GarantiasController` | Apex Class | Busca as garantias da conta para o LWC |
| `garantiasDaConta` | LWC | Exibe as garantias na página da Conta |
| `*Test` | Apex Test | Testes unitários com cobertura da trigger e do controller |

## Estrutura

force-app/main/default/
├── classes/     # Apex + testes
├── triggers/    # AmbienteTrigger
├── lwc/         # garantiasDaConta
├── objects/     # Ambiente__c, Garantia__c
└── flows/       # automações

## Como rodar

sf org login web --alias mobilia-prime
sf project deploy start --source-dir force-app
sf apex run test --code-coverage --result-format human

## Tecnologias

Salesforce Platform · Apex · Lightning Web Components · Flow Builder · Salesforce CLI

---

**Guilherme Silva** — ✏️ LinkedIn: linkedin.com/in/SEU_PERFIL