public without sharing class BusinessHoursHelper {

	// Get the business hours for the default Salesforce organization
	// Get the business hours for the org
     public static BusinessHours customerPickupBusinessHours {
          get {
               if (customerPickupBusinessHours == null) {
                    customerPickupBusinessHours = [
                         SELECT Id,Name
                         FROM BusinessHours 
                         WHERE Name = 'CustomerPickupHours' LIMIT 1
                    ];
               }

               return customerPickupBusinessHours;
          }
          set;
     }		
}