public with sharing class EmployeeAssetTriggerHandler {
    
    public static void handle(List<Employee_Asset__c> newRecords , Map<Id, Employee_Asset__c> oldMap)
    {
        if(Trigger.isBefore && Trigger.isInsert)
        {
            EmployeeAssetService.handleBeforeInsert(newRecords);
        }
        if(Trigger.isBefore && Trigger.isUpdate)
        {
            EmployeeAssetService.handleBeforeUpdate(newRecords, oldMap);
        }
        if(Trigger.isAfter && Trigger.isInsert)
        {
            EmployeeAssetService.handleAfterInsert(newRecords);
        }

        if(Trigger.isAfter && Trigger.isUpdate)
        {
            EmployeeAssetService.handleAfterUpdate(newRecords, oldMap);
        }
    }
}