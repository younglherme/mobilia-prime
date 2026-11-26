trigger AmbienteTrigger on Ambiente__c (after insert, after update, after delete, after undelete) {
    AmbienteTriggerHandler.recalcularValores(Trigger.new, Trigger.oldMap);
}