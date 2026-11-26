/**
 * Mantém Opportunity.Valor_dos_Ambientes__c igual à soma de Ambiente__c.Valor__c.
 * Chamado pelo AmbienteTrigger em after insert, update, delete e undelete.
 */
public without sharing class AmbienteTriggerHandler {

    public static void recalcularValores(List<Ambiente__c> novos, Map<Id, Ambiente__c> antigos) {
        Set<Id> oppIds = new Set<Id>();

        if (novos != null) {
            // insert, update e undelete
            for (Ambiente__c amb : novos) {
                Ambiente__c antigo = (antigos == null) ? null : antigos.get(amb.Id);
                Boolean mudou = antigo == null
                    || antigo.Valor__c != amb.Valor__c
                    || antigo.Opportunity__c != amb.Opportunity__c;
                if (!mudou) {
                    continue;
                }
                if (amb.Opportunity__c != null) {
                    oppIds.add(amb.Opportunity__c);
                }
                // se trocou de oportunidade, a antiga também precisa ser recalculada
                if (antigo != null && antigo.Opportunity__c != null) {
                    oppIds.add(antigo.Opportunity__c);
                }
            }
        } else if (antigos != null) {
            // delete
            for (Ambiente__c amb : antigos.values()) {
                if (amb.Opportunity__c != null) {
                    oppIds.add(amb.Opportunity__c);
                }
            }
        }

        if (oppIds.isEmpty()) {
            return;
        }

        // começa com zero para a oportunidade que ficou sem ambientes
        Map<Id, Decimal> somas = new Map<Id, Decimal>();
        for (Id oppId : oppIds) {
            somas.put(oppId, 0);
        }

        for (AggregateResult ar : [
            SELECT Opportunity__c opp, SUM(Valor__c) total
            FROM Ambiente__c
            WHERE Opportunity__c IN :oppIds
            GROUP BY Opportunity__c
        ]) {
            Decimal total = (Decimal) ar.get('total');
            somas.put((Id) ar.get('opp'), total == null ? 0 : total);
        }

        List<Opportunity> paraAtualizar = new List<Opportunity>();
        for (Id oppId : somas.keySet()) {
            paraAtualizar.add(new Opportunity(Id = oppId, Valor_dos_Ambientes__c = somas.get(oppId)));
        }
        update paraAtualizar;
    }
}