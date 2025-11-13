public class RFQEmailTemplate {
  
    public Id iId { get; set; }
    public Id cId { get; set; }
    public String getFormattedTime() {
        if(ship != null && ship.Pick_Up_Date_Time__c != null) {
            return ship.Pick_Up_Date_Time__c.hour() + ':' + ship.Pick_Up_Date_Time__c.minute();
        }
        else {
            return null;
        }
    }
    private Shipment__c shipP {get;set;}
    public List<Shipment_Delivery_Group__c> shipGroupsP {get;set;}
    public Shipment__c ship {
        get {
            if (shipP == null) {
                shipP = [SELECT Id, Name, Total_Weight_of_the_Load__c, Truck_Type_Required__c, Truck_Type_Text__c, Width_of_the_Load__c, Tarp_Required__c, Ship_or_Pick_up_Date__c,
                         Special_Notes__c, Date_Needed__c, Delivery_Area__c, Height_of_the_Load_Inches__c, Is_the_load_stackable__c, Longest_Length_Item_Inches__c,Longest_Length_Item_Feet__c,
                         Arrival_Date__c, Pick_Up_Date_Time__c, Purchase_Order__c, Purchase_Order__r.Name, Delivery_Time__c,
                                (SELECT Id, Drop_Group_Weight__c, Name, Delivery_Route_Order__c, Street__c, City__c, State__c, Zip_Code__c, Order_Longest_Length__c,Order_Weight__c
                                 FROM Shipment_Delivery_Groups__r Order By Delivery_Route_Order__c ASC) 
                            FROM Shipment__c WHERE Id = :iId];
                shipGroupsP = new List<Shipment_Delivery_Group__c>();
                Map<String,Shipment_Delivery_Group__c> mapShipGroup = new Map<String,Shipment_Delivery_Group__c>();
                for(Shipment_Delivery_Group__c shpGroup :  shipP.Shipment_Delivery_Groups__r){
                    if(mapShipGroup.get(shpGroup.Street__c) != null){
                        shpGroup.Drop_Group_Weight__c = shpGroup.Order_Weight__c + mapShipGroup.get(shpGroup.Street__c).Order_Weight__c;
                        mapShipGroup.put(shpGroup.Street__c, shpGroup);
                    }
                    else {
                        shpGroup.Drop_Group_Weight__c = shpGroup.Order_Weight__c;
                        mapShipGroup.put(shpGroup.Street__c, shpGroup);
                    }
                    
                }
                shipGroupsP = mapShipGroup.values();
            }
            return shipP;
        }
    }
    private Contact conP {get;set;}
    public Contact con {
        get {
            if (conP == null) {
                conP = [SELECT Id, Name, firstname, Email, Account.name 
                            FROM Contact WHERE Id = :cId];
            }
            return conP;
        }
    }
    


}