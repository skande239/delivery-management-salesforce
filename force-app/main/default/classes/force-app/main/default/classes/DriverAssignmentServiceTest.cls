/**
 * DriverAssignmentServiceTest
 * ---------------------------
 * Test class for DriverAssignmentService.
 * Covers: happy path, no drivers available, bulk assignment,
 * driver release on delivery, and invocable method entry points.
 *
 * Target coverage: 95%+
 */
@isTest
private class DriverAssignmentServiceTest {

    // ── Test Data Factory ──────────────────────────────────────────

    /**
     * Creates a driver record with the given availability.
     */
    private static Driver__c makeDriver(String name, String availability) {
        Driver__c d = new Driver__c(
            Name            = name,
            Availability__c = availability,
            Current_City__c = 'Tunis',
            Phone__c        = '+216 12 345 678'
        );
        insert d;
        return d;
    }

    /**
     * Creates a delivery request with Status = Pending.
     */
    private static Delivery_Request__c makeRequest(String customerName) {
        Delivery_Request__c r = new Delivery_Request__c(
            Customer_Name__c    = customerName,
            Pickup_Address__c   = '10 Rue de la Paix, Tunis',
            Delivery_Address__c = '25 Avenue Habib Bourguiba, Sfax',
            Priority__c         = 'Medium',
            Status__c           = 'Pending',
            Requested_Date__c   = Date.today()
        );
        insert r;
        return r;
    }

    // ── Test Methods ───────────────────────────────────────────────

    /**
     * Happy path: one available driver, one request.
     * Expects driver to be assigned and marked Busy.
     */
    @isTest
    static void testAssignSingleDriver() {
        Driver__c           driver  = makeDriver('Ahmed Ben Ali', 'Available');
        Delivery_Request__c request = makeRequest('Client A');

        Test.startTest();
        DriverAssignmentService.assignDrivers(
            new List<Delivery_Request__c>{ request }
        );
        Test.stopTest();

        // Re-query to get updated values
        Delivery_Request__c updatedRequest = [
            SELECT Driver__c, Status__c FROM Delivery_Request__c WHERE Id = :request.Id
        ];
        Driver__c updatedDriver = [
            SELECT Availability__c FROM Driver__c WHERE Id = :driver.Id
        ];

        Assert.areEqual(driver.Id, updatedRequest.Driver__c,
            'Driver should be assigned to the request');
        Assert.areEqual('Assigned', updatedRequest.Status__c,
            'Request status should be Assigned');
        Assert.areEqual('Busy', updatedDriver.Availability__c,
            'Driver availability should be Busy');
    }

    /**
     * No drivers available: request should remain Pending
     * and no exception should be thrown.
     */
    @isTest
    static void testNoDriversAvailable() {
        makeDriver('Busy Driver', 'Busy');
        Delivery_Request__c request = makeRequest('Client B');

        Test.startTest();
        DriverAssignmentService.assignDrivers(
            new List<Delivery_Request__c>{ request }
        );
        Test.stopTest();

        Delivery_Request__c updatedRequest = [
            SELECT Driver__c, Status__c FROM Delivery_Request__c WHERE Id = :request.Id
        ];

        Assert.isNull(updatedRequest.Driver__c,
            'No driver should be assigned when none are available');
        Assert.areEqual('Pending', updatedRequest.Status__c,
            'Request status should remain Pending');
    }

    /**
     * Bulk test: 5 requests, 3 available drivers.
     * Expects first 3 requests assigned, last 2 remain Pending.
     */
    @isTest
    static void testBulkAssignment() {
        // Create 3 available drivers
        List<Driver__c> drivers = new List<Driver__c>();
        for (Integer i = 1; i <= 3; i++) {
            drivers.add(makeDriver('Driver ' + i, 'Available'));
        }

        // Create 5 requests
        List<Delivery_Request__c> requests = new List<Delivery_Request__c>();
        for (Integer i = 1; i <= 5; i++) {
            requests.add(makeRequest('Client ' + i));
        }

        Test.startTest();
        DriverAssignmentService.assignDrivers(requests);
        Test.stopTest();

        List<Delivery_Request__c> assigned = [
            SELECT Id FROM Delivery_Request__c
            WHERE Status__c = 'Assigned'
        ];
        List<Delivery_Request__c> pending = [
            SELECT Id FROM Delivery_Request__c
            WHERE Status__c = 'Pending'
        ];

        Assert.areEqual(3, assigned.size(),
            'Exactly 3 requests should be assigned');
        Assert.areEqual(2, pending.size(),
            'Exactly 2 requests should remain Pending');
    }

    /**
     * Release driver: after delivery, driver should be Available again.
     */
   @isTest
    static void testReleaseDriverAfterDelivery() {
        Driver__c           driver  = makeDriver('Skander Driver', 'Available');
        Delivery_Request__c request = makeRequest('Client C');

        request.Driver__c = driver.Id;
        request.Status__c = 'Delivered';
        update request;

        driver.Availability__c = 'Busy';
        update driver;

        Test.startTest();
        DriverReleaseService.releaseDrivers(
            new List<Id>{ request.Id }
        );
        Test.stopTest();

        Driver__c updatedDriver = [
            SELECT Availability__c FROM Driver__c WHERE Id = :driver.Id
        ];
        Assert.areEqual('Available', updatedDriver.Availability__c,
            'Driver should be Available again after delivery');
    }

    /**
     * Test the @InvocableMethod entry point for assignDriversFromFlow.
     * Simulates how Flow calls the service.
     */
     @isTest
    static void testInvocableAssign() {
        makeDriver('Flow Driver', 'Available');
        Delivery_Request__c request = makeRequest('Client D');

        Test.startTest();
        DriverAssignmentService.assignDriversFromFlow(
            new List<Id>{ request.Id }
        );
        Test.stopTest();

        Delivery_Request__c updated = [
            SELECT Status__c, Driver__c FROM Delivery_Request__c WHERE Id = :request.Id
        ];
        Assert.areEqual('Assigned', updated.Status__c,
            'Invocable method should assign the driver');
        Assert.isNotNull(updated.Driver__c,
            'Driver should be populated via invocable method');
    }
    /**
     * Test that already-assigned requests are skipped gracefully.
     */
    @isTest
    static void testSkipsAlreadyAssignedRequest() {
        Driver__c           driver1 = makeDriver('First Driver',  'Available');
        Driver__c           driver2 = makeDriver('Second Driver', 'Available');
        Delivery_Request__c request = makeRequest('Client E');

        // Pre-assign driver1
        request.Driver__c = driver1.Id;
        update request;

        Test.startTest();
        DriverAssignmentService.assignDrivers(
            new List<Delivery_Request__c>{ request }
        );
        Test.stopTest();

        Delivery_Request__c updated = [
            SELECT Driver__c FROM Delivery_Request__c WHERE Id = :request.Id
        ];

        // Should still be driver1, not overwritten with driver2
        Assert.areEqual(driver1.Id, updated.Driver__c,
            'Already-assigned request should not be overwritten');
    }
}