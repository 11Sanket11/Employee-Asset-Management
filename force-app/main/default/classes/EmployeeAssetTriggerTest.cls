@isTest
public with sharing class EmployeeAssetTriggerTest {

// A. Assignment validation

    //Test 1 : Assign asset to inactive staff
    // Setup: Create a Staff record with Active = true and an Available Asset.
    // Action: Insert an Employee_Asset__c record with Status = Assigned.
    // Expected: The insert should succeed and asset status should change from Available to Assigned. 


    @isTest
    static void testSuccessfulAssignment()
    {
        Staff__c staff = new Staff__c(
            Name = 'John',
            Department__c = 'IT',
            Active__c = true
        );
        insert staff;

        Asset__c asset = new Asset__c(
            Name = 'Dell Laptop 1',
            Asset_Type__c = 'Laptop',
            Status__c = 'Available',
            Purchase_Date__c = Date.today()
        );
        insert asset;

        Test.startTest();

        Employee_Asset__c assignment = new Employee_Asset__c(
            Staff__c = staff.Id,
            CompanyAsset__c = asset.Id,
            Assignment_Date__c = Date.today(),
            Status__c = 'Assigned'
        );
        insert assignment;

        Test.stopTest();

        // Query the Asset again and verify that the trigger changed its status.
        Asset__c updatedAsset = [
            SELECT Id, Status__c
            FROM Asset__c
            WHERE Id = :asset.Id
        ];

        System.assertEquals('Assigned', updatedAsset.Status__c);
    }

    // Test 2 : 
    // Setup: Create a Staff record with Active = false and an Available Asset.
    // Action: Insert an Employee_Asset__c record with Status = Assigned.
    // Expected: The insert should fail with a validation error.

    @isTest
    static void testInactiveStaffAssignment ()
    {
        Staff__c staff = new Staff__c (Name = 'Wilson', Active__c = false , Department__c = 'Finance' );
        insert staff;
        Asset__c asset = new Asset__c (Name = 'LG Monitor', Status__c = 'Available', Asset_Type__c = 'Monitor');
        insert asset;

        Test.startTest();

        Employee_Asset__c assignment = new Employee_Asset__c (Staff__c = staff.Id, CompanyAsset__c = asset.Id, Assignment_Date__c = Date.Today(), Status__c = 'Assigned');
        
        Boolean errorOccurred = false;

        try
        {
            insert assignment;
        }
        catch(DmlException e)
        {
            errorOccurred = true;
            System.assert(e.getMessage().contains('The Staff must be active.'));
        }
        
        Test.stopTest();

        System.assertEquals(true, errorOccurred);
    }

    // Test 3 : Assignment without Staff
    // Setup: Create an Available Asset.
    // Action: Insert an Assigned Employee Asset without Staff__c.
    // Expected: The insert should fail because Staff is required for an assignment.

    @isTest 
    static void assignmentWithoutStaff()
    {
        Asset__c asset = new Asset__c (Name= 'HP Desktop', Asset_Type__C = 'Desktop', Purchase_Date__c = Date.newInstance(2026, 06, 22), Status__c = 'Available');
    
        insert asset;

        Employee_Asset__c assignment = new Employee_Asset__c (CompanyAsset__c = asset.Id , Status__c = 'Assigned', Assignment_Date__c = Date.Today());

        Test.startTest();

        Boolean errorOccurred = false;

        try 
        {
            insert assignment;
        }
        catch(DmlException e)
        {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Staff is required.'));
        }

        Test.stopTest();

        System.assertEquals(true, errorOccurred);

    }

    // Test 4 : Assignment without Asset
    // Setup: Create an active Staff record.
    // Action: Insert an Assigned Employee Asset without the asset lookup.
    // Expected: The insert should fail because an Asset is required for an assignment.

    @isTest
    static void assignmentWithoutAsset()
    {
        Staff__c staff = new Staff__c (Name= 'Devid', Active__c = true, Department__c = 'Sales');
        insert staff;

        Employee_Asset__c assignment = new Employee_Asset__c (Status__c = 'Assigned', Staff__c = staff.Id, Assignment_Date__c = Date.newInstance(2026, 8, 14));

        Boolean errorOccurred = false;

        Test.startTest();

        try
        {
            insert assignment;
        }
        catch(DmlException e)
        {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Asset is required.'));
        }

        Test.stopTest();

        System.assertEquals(true, errorOccurred);

    }

    // Test 5 : Assign an unavailable asset
    // Setup: Create an active Staff record and an Asset whose Status is Maintenance, Assigned, or Retired.
    // Action: Insert an Assigned Employee Asset referencing that Asset.
    // Expected: The insert should fail because the Asset is not Available.

    @isTest 
    static void testUnavailableAssetAssignment()
    {
        Asset__c asset = new Asset__c (Name= 'Lenovo Tablet', Status__c = 'Assigned', Asset_Type__c = 'Tablet', Purchase_Date__c = Date.newInstance(2025, 1, 5));
        insert asset;

        Staff__c staff = new Staff__c (Name= 'Andrew', Active__c = true, Department__c = 'HR');
        insert staff;

        Employee_Asset__c assignment = new Employee_Asset__c (Status__c = 'Assigned', Staff__c = staff.Id, CompanyAsset__c = asset.Id, Assignment_Date__c = Date.Today());

        Boolean errorOccurred = false;

        Test.startTest();

        try {
            insert assignment;
        } catch (DmlException e) {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Asset is not available.'));
        }

        Test.stopTest();
        
        System.assertEquals(true, errorOccurred);
    }


// B : Duplicate assignment prevention

    // Test 1 : Assign the same asset twice
    // Setup: Create an active Staff record and an Available Asset. Insert one Assigned Employee Asset.
    // Action: Try inserting a second Assigned Employee Asset for the same Asset.
    // Expected: The second insert should fail; the Asset must not have two active assignments.

    @isTest
    static void testDuplicateAssetAssignment()
    {
        Staff__c staff = new Staff__c (Name = 'Stacy', Active__c = true, Department__c = 'Sales');
        insert staff;

        Asset__c asset = new Asset__c (Name= 'Samsung Galaxy S26', Status__c = 'Available', Asset_Type__c = 'Mobile', Purchase_Date__c = Date.newInstance(2026, 6, 7));
        insert asset;

        Employee_Asset__c assignment = new Employee_Asset__c(Staff__c = staff.Id, CompanyAsset__c = asset.Id, Status__c = 'Assigned', Assignment_Date__c = Date.Today());
        insert assignment;

        Staff__c staff2 = new Staff__c (Name= 'Emily', Active__c = true , Department__c = 'Finance');
        insert staff2;

        Employee_Asset__c assignment2 = new Employee_Asset__c (Status__c = 'Assigned', Staff__c = staff2.Id, CompanyAsset__c = asset.Id, Assignment_Date__c = Date.Today());

        Boolean errorOccurred = false; 

        Test.startTest();

        try 
        {            
           
            insert assignment2;
        }
        catch(DmlException e)
        {
            errorOccurred = true;

            System.assert(e.getMessage().contains('Asset is already assigned.'));
        }

        Test.stopTest();

        System.assertEquals(true, errorOccurred);

    }

    // Test 2 : Allow historical assignments
    // Setup: Create an Asset and an Employee Asset record with Status = Returned.
    // Action: Create a new Assigned Employee Asset for the same Asset, after ensuring the Asset itself is Available.
    // Expected: The historical Returned record should not count as an active assignment.

    @isTest
    static void testAllowHistoricalAssignments()
    {
        // data for assignment with Returned status
        Staff__c staff= new Staff__c (Name= 'Dane', Active__c = true, Department__c = 'HR');
        insert staff;

        Asset__C asset = new Asset__c (Name= 'Asus Laptop', Asset_Type__c = 'Laptop', Status__c = 'Available', Purchase_Date__c = Date.newInstance(2020, 03, 05));
        insert asset;

        Employee_Asset__c assignment = new Employee_Asset__c (Staff__c = staff.Id, CompanyAsset__c = asset.Id, Status__c = 'Returned', Assignment_Date__c = Date.newInstance(2025 , 03, 25), Return_Date__c = Date.newInstance(2026, 5, 01));
        insert assignment;

        // data for new assignment with Assigned status and using the same asset
        Staff__c staff2 = new Staff__c (Name= 'Jack', Department__c = 'IT', Active__c = true);
        insert staff2;

        Employee_Asset__c assignment2 = new Employee_Asset__c (Staff__c = staff2.Id, CompanyAsset__c = asset.Id , Status__c = 'Assigned', Assignment_Date__c = Date.Today());

        insert assignment2;

        Asset__c updatedAsset = [Select Id, Status__c From Asset__c Where Id = :assignment2.CompanyAsset__c];
    
        System.assertEquals('Assigned', updatedAsset.Status__c);

    }

// C. Updating assignments

    // Test 1: Return an assigned asset
    // Setup: Create an active assignment and confirm the Asset is Assigned.
    // Action: Update the Employee Asset from: Assigned → Returned
    // Expected: The related Asset becomes: Assigned → Available

    @isTest
    static void testReturnAssignedAsset()
    {
        // data for the assignment with an Assigned asset. 
        Staff__c staff = new Staff__c (Name= 'Angelina', Department__c = 'Finance', Active__c = true);
        insert staff;

        Asset__c asset = new Asset__c (Name= 'Acer Monitor', Asset_Type__c = 'Monitor', Status__c = 'Available', Purchase_Date__c = Date.newInstance(2024, 8, 19));
        insert asset;

        Employee_Asset__c assignment = new Employee_Asset__c (Staff__c = staff.Id, CompanyAsset__c = asset.Id, Status__c = 'Assigned', Assignment_Date__c = Date.newInstance(2026, 3, 31));
        insert assignment;

        // change the assignment status to Returned, check if the asset is also updated to Available
        Employee_Asset__c assignmentToUpdate = [Select Id, Status__c, CompanyAsset__c, Return_Date__c From Employee_Asset__c Where Id = :assignment.Id];
        assignmentToUpdate.Status__c = 'Returned';
        assignmentToUpdate.Return_Date__c = Date.Today();

        Test.startTest();

        update assignmentToUpdate;

        Test.stopTest();

        Asset__c updatedAsset = [Select Id, Status__c From Asset__c Where Id = :assignmentToUpdate.CompanyAsset__c];

        System.assertEquals('Available', updatedAsset.Status__c);
    }

    // Test 2: Change the asset on an active assignment
    // Setup: Create: Asset A → Assigned and Asset B → Available and an active Employee Asset assignment using Asset A.
    // Action: Change the assignment's Asset from Asset A to Asset B.
    // Expected: Asset A → Available and Asset B → Assigned

    @isTest
    static void testChangeAssignedAsset()
    {
        Staff__c staff = new Staff__c (Name= 'Julia', Active__c = true, Department__c = 'Sales');
        insert staff;

        Asset__c asset1 = new Asset__c (Name= 'Dell Inspire', Status__c = 'Available', Asset_Type__c = 'Laptop', Purchase_Date__c = Date.newInstance(2022, 05, 26));
        insert asset1;

        Asset__c asset2 = new Asset__C (Name= 'HP Pavellion', Status__c = 'Available', Asset_Type__c = 'Laptop', Purchase_Date__c = Date.newInstance(2025, 06, 17));
        insert asset2;

        Employee_Asset__c assignment = new Employee_Asset__c (Status__c = 'Assigned', Staff__c = staff.Id, CompanyAsset__c = asset1.Id, Assignment_Date__c = Date.newInstance(2023, 04, 5));
        insert assignment;

        Employee_Asset__c assignmentToUpdate = [Select Id, CompanyAsset__c From Employee_Asset__c Where Id = :assignment.Id];
        assignmentToUpdate.CompanyAsset__c = asset2.Id;

        Test.startTest();
        update assignmentToUpdate;
        Test.stopTest();

        Asset__c updatedAsset1 = [Select Id, Status__c From Asset__c Where Id = :asset1.Id];
        Asset__c updatedAsset2 = [Select Id, Status__c From Asset__c Where Id = :asset2.Id];

        System.assertEquals('Available', updatedAsset1.Status__c);
        System.assertEquals('Assigned', updatedAsset2.Status__c);

    }

    // Test 3: Switch the Staff for an Inactive Staff and validate the Employee_Asset__c record. 
    // Setup: Create an active assignment. Then create a new staff that is inactive. Assign that staff to the assignment to check if the update fails.
    // Action: Update the assignment so that it is assigned to that inactive Staff record.
    // Expected: The update should be rejected with the inactive-staff validation.

    @isTest
    static void testStaffSwitchValidation()
    {
        Staff__c staff1 = new Staff__c (Name='Jennie', Department__c='IT', Active__c = true);
        insert staff1;

        Asset__c asset = new Asset__c (Name='Iphone 17', Status__c = 'Available', Asset_Type__c='Mobile', Purchase_Date__c= Date.newInstance(2025, 8, 19));
        insert asset;

        Employee_Asset__c assignment = new Employee_Asset__c (Staff__c = staff1.Id, CompanyAsset__c = asset.Id, Status__c = 'Assigned', Assignment_Date__c = Date.newInstance(2025,9,25));
        insert assignment;

        //Create new Inactive staff and update the assignment with that staff
        Staff__c staff2 = new Staff__c (Name='Jacky', Active__c = false, Department__c = 'Sales');
        insert staff2;

        Employee_Asset__c assignmentToUpdate = [Select Id, Staff__c From Employee_Asset__c Where Id = :assignment.Id];
        assignmentToUpdate.Staff__c = staff2.Id;

        Boolean errorOccurred = false;

        Test.startTest();
        try
        {
            update assignmentToUpdate;
        }
        catch(DmlException e)
        {
            errorOccurred = true;

            System.debug('Exception : ' + e.getMessage());
            System.debug('Dml error : ' + e.getDmlMessage(0));

            System.assert(e.getMessage().contains('Staff must be active.'));

        }

        Test.stopTest();        
        System.assertEquals(true, errorOccurred);
    }

    // Test 4: Update assignment to an unavailable asset
    // Setup: Create an active assignment and another Asset whose status is not Available.
    // Action: Change the assignment's Asset to that unavailable Asset while the assignment remains Assigned.
    // Expected: The update should be rejected because the new Asset isn't Available.

    @isTest
    static void testUpdateToUnavailableAsset()
    {
        Staff__c staff = new Staff__c (Name= 'Kevin', Active__c = true, Department__c = 'HR');
        insert staff;

        Asset__c asset1 = new Asset__c (Name= 'Intex Desktop', Asset_Type__c = 'Desktop', Status__c = 'Available', Purchase_Date__c = Date.newInstance(2022, 11, 11));
        insert asset1;

        Employee_Asset__c assignment = new Employee_Asset__c (Staff__c = staff.Id, CompanyAsset__c = asset1.Id, Status__c = 'Assigned', Assignment_Date__c = Date.newInstance(2025, 01, 03));
        insert assignment; 

        Asset__c asset2 = new Asset__c (Name = 'Acer Predator', Asset_Type__c = 'Laptop', Status__c = 'Maintenance', Purchase_Date__c = Date.newInstance(2025, 06, 05));
        insert asset2;

        Employee_Asset__c assignmentToUpdate = [Select Id, Status__c, CompanyAsset__c From Employee_Asset__c Where Id = :assignment.Id];

        assignmentToUpdate.CompanyAsset__c = asset2.Id;
        Boolean errorOccurred = false; 

        Test.startTest();

        try
        {
            update assignmentToUpdate;
        }
        catch(DmlException e)
        {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Asset is not available.'));
        }
        Test.stopTest();

        system.assertEquals(true, errorOccurred);

    }

// D. Bulk and transaction tests

    // Test 1. Insert many assignments together
    // Setup: Create up to 200 active Staff records and 200 distinct Available Assets.
    // Action: Create up to 200 Assigned Employee Asset records and insert them in one DML statement:
    // insert assignments;

    // Expected: Valid records should process correctly, and each related Asset should become Assigned.
    // This helps verify that your trigger is truly bulk-safe.
    @isTest
    static void testBulkAssignment()
    {
        List<Staff__c> staffList = new List<Staff__c>();
        List<Asset__c> assetList = new List<Asset__c>();

        for(Integer i=1 ; i<=200 ; i++)
        {
            Staff__c staff = new Staff__c (Name= 'Staff ' + i , Active__c = true);
            staffList.add(staff);

            Asset__c asset = new Asset__C (Name= 'Asset '+ i, Status__c = 'Available');
            assetList.add(asset);
        }

        insert staffList;
        insert assetList;

        List<Employee_Asset__c> assignmentList = new List<Employee_Asset__c> ();

        for(Integer i=0; i<200; i++)
        {
            Employee_Asset__c assignment = new Employee_Asset__c();
            assignment.Staff__c = staffList[i].Id;
            assignment.CompanyAsset__c = assetList[i].Id;
            assignment.Status__c = 'Assigned';

            assignmentList.add(assignment);
        }

        Test.startTest();
            insert assignmentList;
        Test.stopTest();

        Set<Id> assetIds = new Set<Id>();

        for(Employee_Asset__c assignment : assignmentList)
        {
            if(assignment.CompanyAsset__c != null)
            {
                assetIds.add(assignment.CompanyAsset__c);
            }
        }

        List<Asset__c> updatedAssetList = [Select Id, Status__c From Asset__c Where Id IN :assetIds];

        system.assertEquals(200, updatedAssetList.size());

        for(Asset__c asset : updatedAssetList)
        {
            System.assertEquals('Assigned', asset.Status__c);
        }
    }

    // Test 2: Duplicate assets within one bulk insert
    // Setup: Create one active Staff and one Available Asset.
    // Create two new Employee Asset records that both reference that same Asset.
    // Action: Insert both in one transaction:
    // insert new List<Employee_Asset__c>{assignment1, assignment2};
    // Expected: The duplicate should be prevented with:
    // Duplicate asset assignment. 

    @isTest
    static void testDuplicatesInBulkInsert()
    {
        Staff__c staff = new Staff__c (Name='Hermoine', Active__c = true, Department__c = 'IT');
        insert staff;

        Asset__c asset = new Asset__c (Name= 'HP Pavillion', Asset_Type__c = 'Laptop', Status__c = 'Available', Purchase_Date__c = Date.newInstance(2023, 04, 18));
        insert asset;

        Employee_Asset__c assignment1 = new Employee_Asset__c(Staff__c = staff.Id, CompanyAsset__c = asset.Id, Status__c = 'Assigned', Assignment_Date__c = Date.Today());
        Employee_Asset__C assignment2 = new Employee_Asset__c(Staff__c = staff.Id, CompanyAsset__c = asset.Id, Status__c = 'Assigned', Assignment_Date__c = Date.Today());

        Boolean errorOccurred = false;

        Test.startTest();
        try 
        {
            insert new List<Employee_Asset__c> {assignment1, assignment2};
        }
        catch(DmlException e)
        {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Duplicate asset assignment.'));
        }

        Test.stopTest();

        system.assertEquals(true, errorOccurred);
    }


}