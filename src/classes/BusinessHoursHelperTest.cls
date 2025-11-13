@isTest
private class BusinessHoursHelperTest {

    @isTest
    static void testCustomerPickupBusinessHours() {

        Test.startTest();
        // Retrieve the BusinessHours using the helper class
        BusinessHours retrievedBusinessHours = BusinessHoursHelper.customerPickupBusinessHours;
        Test.stopTest();

        // Assert that the retrieved BusinessHours is not null
        System.assertNotEquals(null, retrievedBusinessHours, 'BusinessHours not retrieved');

        // Assert that the retrieved BusinessHours matches the inserted sample BusinessHours
        System.assertEquals('CustomerPickupHours', retrievedBusinessHours.Name, 'Incorrect BusinessHours Name');
    }
}