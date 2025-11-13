global class LogisticsWrapper implements Comparable {
	public Order ord;
    
    // Constructor
    public LogisticsWrapper(Order o) {
        ord = o;
    }
    
    // Compare orders based on the truck order.
    global Integer compareTo(Object compareTo) {
        Integer returnValue = 0;
        /*
        LogisticsWrapper compareToOrd = (LogisticsWrapper)compareTo;
        
        // The return value of 0 indicates that both elements are equal.
        
        if (ord.Truck_Group__c > compareToOrd.ord.Truck_Group__c) {
            // Set return value to a positive value.
            returnValue = 1;
        } else if (ord.Truck_Group__c < compareToOrd.ord.Truck_Group__c) {
            // Set return value to a negative value.
            returnValue = -1;
        } else if ((ord.Truck_Group__c == null) && (compareToOrd.ord.Truck_Group__c != null)){
            // nulls-first implementation
            returnValue = -1;
        } else if ((ord.Truck_Group__c != null) && (compareToOrd.ord.Truck_Group__c == null)){
            // nulls-first implementation
            returnValue = 1;
        }        */
        return returnValue;       
    }
}