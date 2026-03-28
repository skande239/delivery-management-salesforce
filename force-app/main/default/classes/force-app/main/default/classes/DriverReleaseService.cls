/**
 * DriverReleaseService
 * --------------------
 * Releases a driver back to Available when a delivery is completed.
 * Called from Flow via @InvocableMethod.
 */
public with sharing class DriverReleaseService {

    @InvocableMethod(
        label='Release Driver After Delivery'
        description='Sets driver availability back to Available when delivery is complete.'
    )
    public static void releaseDrivers(List<Id> requestIds) {

        List<Delivery_Request__c> requests = [
            SELECT Id, Driver__c
            FROM Delivery_Request__c
            WHERE Id IN :requestIds
            AND Driver__c != null
        ];

        Set<Id> driverIds = new Set<Id>();
        for (Delivery_Request__c req : requests) {
            driverIds.add(req.Driver__c);
        }

        if (driverIds.isEmpty()) return;

        List<Driver__c> driversToRelease = [
            SELECT Id, Availability__c
            FROM Driver__c
            WHERE Id IN :driverIds
        ];

        for (Driver__c driver : driversToRelease) {
            driver.Availability__c = 'Available';
        }

        update driversToRelease;
    }
}