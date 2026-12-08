public with sharing class AccountBatchProcessing implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        return Database.getQueryLocator('Select Id, Name, AnnualRevenue, Description From Account Where Name Like \'Batch Test Account%\' AND AnnualRevenue != null');
    }

    public void execute (Database.BatchableContext bc, List<Account> scope)
    {
        for(Account acc : scope)
        {
            acc.Description = 'Processed by Account batch.';
        }

        update scope;
    }

    public void finish(Database.BatchableContext bc)
    {
        AsyncApexJob jobDetails = [Select Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems From AsyncApexJob Where Id = :bc.getJobId()];

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

        email.setToAddresses(new List<String> {UserInfo.getUserEmail()});

        email.setSubject('Account Batch Processing Summary');

        email.setPlainTextBody('Your account batch processing has finished. \n \n' + 'Chunks processed: ' + jobDetails.JobItemsProcessed + ' of: ' + jobDetails.TotalJobItems + ' \n ' + 'Errors: ' + jobDetails.NumberOfErrors );

        system.debug('Email recipient: ' + UserInfo.getUserEmail());

        Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});

        for(Messaging.SendEmailResult result : results)
        {
            if(result.isSuccess())
            {
                System.debug('Salesforce accepted the email.');
            }
            else
            {
                for(Messaging.SendEmailError error : result.getErrors())
                {
                    System.debug('Email error: ' + error.getStatusCode() + ' - ' + error.getMessage());
                }
            }
        }
    }

}