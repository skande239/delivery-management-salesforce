/**
 * DriverAssignmentService
 * -----------------------
 * Handles assigning available drivers to Delivery Requests.
 * Callable from Flow via @InvocableMethod and directly from Apex.
 */
public with sharing class DriverAssignmentService {

    @InvocableMethod(
        label='Assign Driver to Delivery Request'
        description='Finds an available driver and assigns them to the delivery request.'
    )
    public static void assignDriversFromFlow(List<Id> requestIds) {
        List<Delivery_Request__c> requests = [
            SELECT Id, Status__c, Driver__c
            FROM Delivery_Request__c
            WHERE Id IN :requestIds
        ];
        assignDrivers(requests);
    }

    /**
     * Core bulk-safe assignment logic.
     * Uses only 2 SOQL queries regardless of list size.
     */
    public static void assignDrivers(List<Delivery_Request__c> requests) {

        // Filter to only unassigned requests
        List<Delivery_Request__c> unassigned = new List<Delivery_Request__c>();
        for (Delivery_Request__c req : requests) {
            if (req.Driver__c == null) {
                unassigned.add(req);
            }
        }

        if (unassigned.isEmpty()) return;

        // Fetch exactly as many available drivers as we need
        List<Driver__c> availableDrivers = [
            SELECT Id, Name, Availability__c
            FROM Driver__c
            WHERE Availability__c = 'Available'
            LIMIT :unassigned.size()
        ];

        if (availableDrivers.isEmpty()) {
            System.debug(LoggingLevel.WARN,
                'DriverAssignmentService: No available drivers. ' +
                unassigned.size() + ' request(s) remain unassigned.'
            );
            return;
        }

        // Pair each request with a driver
        List<Delivery_Request__c> requestsToUpdate = new List<Delivery_Request__c>();
        List<Driver__c>           driversToUpdate  = new List<Driver__c>();

        for (Integer i = 0; i < unassigned.size(); i++) {
            if (i >= availableDrivers.size()) break;

            Delivery_Request__c req    = unassigned[i];
            Driver__c           driver = availableDrivers[i];

            req.Driver__c = driver.Id;
            req.Status__c = 'Assigned';
            requestsToUpdate.add(req);

            driver.Availability__c = 'Busy';
            driversToUpdate.add(driver);
        }

        if (!requestsToUpdate.isEmpty()) update requestsToUpdate;
        if (!driversToUpdate.isEmpty())  update driversToUpdate;
    }
}