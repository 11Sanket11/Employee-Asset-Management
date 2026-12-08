public with sharing class EmployeeAssetService {
    
        // before insert
    public static void handleBeforeInsert(List<Employee_Asset__c> newRecords)
    {
        Set<Id> staffIds = new Set<Id>();
        Set<Id> assetIds = new Set<Id>();

        // Collect related Staff and Asset IDs
        for(Employee_Asset__c assignment : newRecords)
        {
            if(assignment.Status__c == 'Assigned')
            {
                if(assignment.Staff__c != null)
                {
                    staffIds.add(assignment.Staff__c);
                }

                if(assignment.CompanyAsset__c != null)
                {
                    assetIds.add(assignment.CompanyAsset__c);
                }
            }
        }

        // Query related Staff and Asset records
        List<Staff__c> staffRecords = [
            SELECT Id, Active__c
            FROM Staff__c
            WHERE Id IN :staffIds
        ];

        List<Asset__c> assetRecords = [
            SELECT Id, Status__c
            FROM Asset__c
            WHERE Id IN :assetIds
        ];

        // Convert Lists into Maps for fast lookup
        Map<Id, Staff__c> staffMap = new Map<Id, Staff__c>(staffRecords);
        Map<Id, Asset__c> assetMap = new Map<Id, Asset__c>(assetRecords);

        // Validate each assignment
        for(Employee_Asset__c assignment : newRecords)
        {
            if(assignment.Status__c == 'Assigned')
            {
                // Validate Staff
                if(assignment.Staff__c == null)
                {
                    assignment.addError('Staff is required.');
                }
                else if(!staffMap.containsKey(assignment.Staff__c))
                {
                    assignment.addError('Staff record could not be found.');
                }
                else
                {
                    Staff__c relatedStaff = staffMap.get(assignment.Staff__c);

                    if(!relatedStaff.Active__c)
                    {
                        assignment.addError('The Staff must be active.');
                    }
                }

                // Validate Asset
                if(assignment.CompanyAsset__c == null)
                {
                    assignment.addError('Asset is required.');
                }
                else if(!assetMap.containsKey(assignment.CompanyAsset__c))
                {
                    assignment.addError('Asset record could not be found.');
                }
                else
                {
                    Asset__c relatedAsset = assetMap.get(assignment.CompanyAsset__c);

                    if(relatedAsset.Status__c != 'Available')
                    {
                        assignment.addError('Asset is not available.');
                    }
                }
            }
        }

        // Find the existing assignments and Already Assigned Assets.
        List<Employee_Asset__c> existingAssignments = [Select Id, CompanyAsset__c, Status__c From Employee_Asset__c Where CompanyAsset__c IN :assetIds AND Status__c = 'Assigned'];
        Set<Id> alreadyAssignedAssetIds = new Set<Id>();

        for(Employee_Asset__c existingAssignment : existingAssignments)
        {
            alreadyAssignedAssetIds.add(existingAssignment.CompanyAsset__c);
        }

        // Validate existing assignments and duplicate assets in the current transaction.
        Set<Id> incomingAssetIds = new Set<Id>();

        for(Employee_Asset__c assignment : newRecords)
        {
            if(assignment.Status__c == 'Assigned')
            {
                if(alreadyAssignedAssetIds.contains(assignment.CompanyAsset__c))
                {
                    assignment.addError('Asset is already assigned.');
                }
                else if(incomingAssetIds.contains(assignment.CompanyAsset__c))
                {
                    assignment.addError('Duplicate asset assignment.');
                }
                else
                {
                    incomingAssetIds.add(assignment.CompanyAsset__c);
                }
            }
        }
    }



    // before update
    public static void handleBeforeUpdate(List<Employee_Asset__c> newRecords, Map<Id, Employee_Asset__c> oldMap)
    {

        Set<Id> assetIds = new Set<Id>();
        Set<Id> staffIds = new Set<Id>();

        for(Employee_Asset__c newAssignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(newAssignment.Id);

            if(newAssignment.Status__c == 'Assigned' && (newAssignment.Status__c != oldAssignment.Status__c || newAssignment.Staff__c != oldAssignment.Staff__c || newAssignment.CompanyAsset__c != oldAssignment.CompanyAsset__c))
            {
                    if(newAssignment.CompanyAsset__c != null)
                    {
                        assetIds.add(newAssignment.CompanyAsset__c);
                    }
                    if(newAssignment.Staff__c != null)
                    {
                        staffIds.add(newAssignment.Staff__c);
                    }
            }
        }

        List<Asset__c> assetList = new List<Asset__c>();
        List<Staff__c> staffList = new List<Staff__c>();

        if(!assetIds.isEmpty())
        {
            assetList = [SELECT Id, Status__c FROM Asset__c WHERE Id IN :assetIds];
        }

        if(!staffIds.isEmpty())
        {
            staffList = [SELECT Id, Active__c FROM Staff__c WHERE Id IN :staffIds];
        }

        Map<Id, Asset__c> assetMap = new Map<Id, Asset__c> (assetList);
        Map<Id, Staff__c> staffMap = new Map<Id, Staff__c> (staffList);

        // Validation
        for(Employee_Asset__c assignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(assignment.Id);

            if(assignment.Status__c == 'Assigned' && (assignment.Status__c != oldAssignment.Status__c || assignment.Staff__c != oldAssignment.Staff__c))
            {
                    // Staff validation
                    if(assignment.Staff__c == null)
                    {
                        assignment.addError('Staff is required.');
                    }
                    else if(!staffMap.containsKey(assignment.Staff__c))
                    {
                        assignment.addError('Staff record could not be found.');
                    }
                    else
                    {
                        Staff__c relatedStaff = staffMap.get(assignment.Staff__c);

                        if(relatedStaff.Active__c == false)
                        {
                            assignment.addError('Staff must be active.');
                        }
                    }
            }

            if(assignment.Status__c == 'Assigned' && (assignment.Status__c != oldAssignment.Status__c || assignment.CompanyAsset__c != oldAssignment.CompanyAsset__c))
            {                
                // Asset validation
                if(assignment.CompanyAsset__c == null)
                {
                    assignment.addError('Asset is required.');
                }
                else if(!assetMap.containsKey(assignment.CompanyAsset__c))
                {
                    assignment.addError('Asset record could not be found.');
                }
                else
                {
                    Asset__c relatedAsset = assetMap.get(assignment.CompanyAsset__c);

                    if(relatedAsset.Status__c != 'Available')
                    {
                        assignment.addError('Asset is not available.');
                    }
                }
            }
        }

        Set<Id> currentAssignments = new Set<Id>();

        // Add currectly updating assignments to the set
        for(Employee_Asset__c newAssignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(newAssignment.Id);

            if(newAssignment.Status__c == 'Assigned' && (newAssignment.Status__c != oldAssignment.Status__c || newAssignment.Staff__c != oldAssignment.Staff__c || newAssignment.CompanyAsset__c != oldAssignment.CompanyAsset__c))
            {
                    currentAssignments.add(newAssignment.Id);
            }
        }

        // Find existing assignments except the ones we are currently updating
        List<Employee_Asset__c> existingAssignments = [Select Id, CompanyAsset__c, Staff__c, Status__c From Employee_Asset__c 
                                                        Where CompanyAsset__c IN :assetIds 
                                                        AND Status__c = 'Assigned' 
                                                        AND Id NOT IN :currentAssignments
                                                      ];

        // Store the AssetIds of all the existingAssignments in a set                                              
        Set<Id> alreadyAssignedAssetIds = new Set<Id> ();

        for(Employee_Asset__c assignment : existingAssignments)
        {
            alreadyAssignedAssetIds.add(assignment.CompanyAsset__c);
        }

        // Validate if asset is already assigned to other Employee_Asset__c record.
        Set<Id> incomingAssetIds = new Set<Id>();

        for(Employee_Asset__c newAssignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(newAssignment.Id);

            if(newAssignment.Status__c == 'Assigned' && (newAssignment.Status__c != oldAssignment.Status__c || newAssignment.Staff__c != oldAssignment.Staff__c || newAssignment.CompanyAsset__c != oldAssignment.CompanyAsset__c))
            {
                    if(alreadyAssignedAssetIds.contains(newAssignment.CompanyAsset__c))
                    {
                        newAssignment.addError('Asset is already assigned.');
                    }
                    else if(incomingAssetIds.contains(newAssignment.CompanyAsset__c))
                    {
                        newAssignment.addError('Duplicate asset assignment.');
                    }
                    else 
                    {
                        incomingAssetIds.add(newAssignment.CompanyAsset__c);
                    }
            }
        }
    }



    // after insert
    public static void handleAfterInsert(List<Employee_Asset__c> newRecords)
    {
        Set<Id> assetIds = new Set<Id>();

        for(Employee_Asset__c assignment : newRecords)
        {
            if(assignment.Status__c == 'Assigned' && assignment.CompanyAsset__c != null)
            {
                assetIds.add(assignment.CompanyAsset__c);
            }
        }

        if(assetIds.isEmpty())
        {
            return;
        }

        List<Asset__c> assetList = [Select Id, Status__c From Asset__c Where Id IN :assetIds];

        for(Asset__c asset : assetList)
        {
            asset.Status__c = 'Assigned';
        }

        update assetList;
    }



    // after update
    public static void handleAfterUpdate(List<Employee_Asset__c> newRecords, Map<Id, Employee_Asset__c> oldMap)
    {
        Set<Id> assetIds = new Set<Id>();

        for(Employee_Asset__c newAssignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(newAssignment.Id);

            // Asset Collection 
            if(newAssignment.Status__c == 'Assigned' && newAssignment.CompanyAsset__c != null)
            {
                assetIds.add(newAssignment.CompanyAsset__c);
            }
            if(oldAssignment.Status__c == 'Assigned' && newAssignment.Status__c == 'Returned' && newAssignment.CompanyAsset__c != null)
            {
                assetIds.add(newAssignment.CompanyAsset__c);
            }
            if(oldAssignment.Status__c == 'Assigned' && newAssignment.Status__c == 'Assigned' && oldAssignment.CompanyAsset__c != newAssignment.CompanyAsset__c)
            {
                if(oldAssignment.CompanyAsset__c != null)
                {
                    assetIds.add(oldAssignment.CompanyAsset__c);
                }
                if(newAssignment.CompanyAsset__c != null)
                {
                    assetIds.add(newAssignment.CompanyAsset__c);
                }
            }
        }

        if(assetIds.isEmpty())
        {
            return;
        }

        // Query the affected Asset records and convert them to map
        List<Asset__c> assetList = [Select Id, Status__c From Asset__c Where Id IN :assetIds];
        Map<Id, Asset__c> assetMap = new Map<Id, Asset__c>(assetList);

        // Creating a map for storage of records to update
        Map<Id,Asset__c> assetsToUpdate = new Map<Id,Asset__c>();
        
        // Loop through the new records to make changes to the asset records.
        for(Employee_Asset__c newAssignment : newRecords)
        {
            Employee_Asset__c oldAssignment = oldMap.get(newAssignment.Id);

            if(oldAssignment.Status__c != newAssignment.Status__c)
            {
                Asset__c relatedAsset;

                if(newAssignment.Status__c == 'Assigned')
                {
                    relatedAsset = assetMap.get(newAssignment.CompanyAsset__c);

                    if(relatedAsset != null)
                    {
                        relatedAsset.Status__c = 'Assigned';
                        assetsToUpdate.put(relatedAsset.Id, relatedAsset);
                    }
                }
                else if(oldAssignment.Status__c == 'Assigned' && newAssignment.Status__c == 'Returned')
                {
                    relatedAsset = assetMap.get(newAssignment.CompanyAsset__c);

                    if(relatedAsset != null)
                    {
                        relatedAsset.Status__c = 'Available';
                        assetsToUpdate.put(relatedAsset.Id, relatedAsset);
                    }
                }
            }

            if(oldAssignment.Status__c == 'Assigned' && newAssignment.Status__c == 'Assigned' && oldAssignment.CompanyAsset__c != newAssignment.CompanyAsset__c)
            {
                Asset__c oldAsset;
                Asset__c newAsset;

                if(oldAssignment.CompanyAsset__c != null)
                {
                    oldAsset = assetMap.get(oldAssignment.CompanyAsset__c);

                    if(oldAsset != null)
                    {
                        oldAsset.Status__c = 'Available';
                        assetsToUpdate.put(oldAsset.Id, oldAsset);
                    }
                    
                }
                if(newAssignment.CompanyAsset__c != null)
                {
                    newAsset = assetMap.get(newAssignment.CompanyAsset__c);

                    if(newAsset != null)
                    {
                        newAsset.Status__c = 'Assigned';
                        assetsToUpdate.put(newAsset.Id,newAsset);
                    }
                    
                }
            }
        }

        update assetsToUpdate.values();
    }
}