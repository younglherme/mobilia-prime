public with sharing class GarantiasController {

    public class GarantiaInfo {
        @AuraEnabled public Id id;
        @AuraEnabled public String nome;
        @AuraEnabled public String status;
        @AuraEnabled public String cobertura;
        @AuraEnabled public Date dataFim;
        @AuraEnabled public Integer diasRestantes;
        @AuraEnabled public Integer casosAbertos;
    }

    @AuraEnabled(cacheable=true)
    public static List<GarantiaInfo> buscarGarantias(Id contaId) {
        List<Garantia__c> garantias = [
            SELECT Id, Name, Status__c, Cobertura__c, Data_de_Fim__c
            FROM Garantia__c
            WHERE Conta__c = :contaId
            WITH USER_MODE
            ORDER BY Data_de_Fim__c ASC
        ];

        Map<Id, Integer> casosPorGarantia = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Garantia__c g, COUNT(Id) n
            FROM Case
            WHERE Garantia__c IN :garantias AND IsClosed = false
            WITH USER_MODE
            GROUP BY Garantia__c
        ]) {
            casosPorGarantia.put((Id) ar.get('g'), (Integer) ar.get('n'));
        }

        List<GarantiaInfo> resultado = new List<GarantiaInfo>();
        for (Garantia__c g : garantias) {
            GarantiaInfo info = new GarantiaInfo();
            info.id = g.Id;
            info.nome = g.Name;
            info.status = g.Status__c;
            info.cobertura = g.Cobertura__c;
            info.dataFim = g.Data_de_Fim__c;
            info.diasRestantes = g.Data_de_Fim__c == null ? null : Date.today().daysBetween(g.Data_de_Fim__c);
            info.casosAbertos = casosPorGarantia.containsKey(g.Id) ? casosPorGarantia.get(g.Id) : 0;
            resultado.add(info);
        }
        return resultado;
    }
}