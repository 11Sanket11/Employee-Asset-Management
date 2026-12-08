public with sharing class overdueOpportunityBatchProcessing implements Database.Batchable<SObject> {
    
    // Start Method
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('Select Id, CloseDate, OwnerId, Owner.Email, IsClosed, AccountId From Opportunity Where CloseDate < TODAY AND isClosed = false');

    }

    // Execute method
    public void execute(Database.BatchableContext bc, List<Opportunity> scope)
    {
        List<Task> opportunityTasks = new List<Taks>();

        for(Opportunity opp : scope)
        {
            Task task = new Task();

            task.OwnerId = opp.OwnerId;
            task.Priority = 'High';
            task.Subject = 'Send Quote';
            task.Status = 'Not Started';
            task.WhatId = opp.AccountId;
            task.ActivityDate = Date.newInstance(Today + 2);
            task.Description = 'The opportunity is overdue. Please close it as soon as possible.';

            opportunityTasks.add(task);
        }

        insert opportunityTasks;

        // Send email to the users getting the tasks assigned
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();

        for(Opportunity opp : scope)
        {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

            email.setToAddresses();
        }

    }

    // Finish Method
    public void finish(Database.BatchableContext bc)
    {
        
    }
}