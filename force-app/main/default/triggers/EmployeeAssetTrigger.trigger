trigger EmployeeAssetTrigger on Employee_Asset__c (before insert, before update, after insert, after update) {

    EmployeeAssetTriggerHandler.handle(Trigger.New, Trigger.OldMap);

}