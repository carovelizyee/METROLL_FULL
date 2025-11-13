public class OrderEmailLogisticsCustomerTemplate {
    
    public Id iId { get; set; }
    public Id cId { get; set; }
    private Shipment__c shipP {get;set;}
    public List<Shipment_Delivery_Group__c> shipGroupsP {get;set;}
    public string ArrivalWindow {get;set;}
    public string AccountName {get;set;}
    public string AccountPhone {get;set;}
    public string VendorName {get;set;}
    public Shipment__c ship {
        get {
            if (shipP == null) {
                shipP = [SELECT Id, Name, Arrival_Date__c, Total_Weight_of_the_Load__c, Truck_Type_Required__c, Truck_Type_Text__c, Width_of_the_Load__c, Tarp_Required__c, Ship_or_Pick_up_Date__c,
                         Special_Notes__c, Date_Needed__c, Delivery_Area__c, Height_of_the_Load_Inches__c, Is_the_load_stackable__c, Longest_Length_Item_Inches__c,Longest_Length_Item_Feet__c,
                         (SELECT Id, AccountName__c, Delivery_Window__c, Purchase_Order__c, Purchase_Order__r.Vendor_Account_Name__r.Name, Purchase_Order__r.Vendor_Account_Name__r.Phone,
                          Drop_Group_Weight__c, Name, Delivery_Route_Order__c, Street__c, City__c, State__c, Zip_Code__c, Order_Longest_Length__c,Order_Weight__c,
                          Order__r.Order_Contact__c,Order__r.Order_Contact__r.email, Order__c, Order__r.OrderReferenceNumber, Order__r.OrderNumber, Order__r.Account.Name, Order__r.Account.Phone
                          FROM Shipment_Delivery_Groups__r Order By Delivery_Route_Order__c ASC) 
                         FROM Shipment__c WHERE Id = :iId];
                shipGroupsP = new List<Shipment_Delivery_Group__c>();
                Map<String,List<Shipment_Delivery_Group__c>> mapShipGroup = new Map<String,List<Shipment_Delivery_Group__c>>();
                for(Shipment_Delivery_Group__c shpGroup :  shipP.Shipment_Delivery_Groups__r){
                    if(con != null && con.Email != null && shpGroup.Order__r.Order_Contact__r.email == con.Email){
                        if(mapShipGroup.get(shpGroup.Order__r.Order_Contact__r.email) != null){
                            List<Shipment_Delivery_Group__c> sdgList = mapShipGroup.get(shpGroup.Order__r.Order_Contact__r.email);
                            sdgList.add(shpGroup);
                            mapShipGroup.put(shpGroup.Order__r.Order_Contact__r.email, sdgList);
                        }
                        else {
                            List<Shipment_Delivery_Group__c> sdgList = new List<Shipment_Delivery_Group__c>();
                            sdgList.add(shpGroup);
                            mapShipGroup.put(shpGroup.Order__r.Order_Contact__r.email, sdgList);
                        }
                        if(ArrivalWindow ==  null && shpGroup.Delivery_Window__c != null){
                            ArrivalWindow = shpGroup.Delivery_Window__c;
                        }
                        if(AccountName ==  null &&  shpGroup.AccountName__c != null){
                            AccountName = shpGroup.AccountName__c;
                        }
                        if(AccountPhone ==  null &&  shpGroup.Order__r.Account.Phone != null){
                            AccountPhone = shpGroup.Order__r.Account.Phone;
                        }
                        if(VendorName ==  null &&  shpGroup.Purchase_Order__r.Vendor_Account_Name__r.Name != null){
                            VendorName = shpGroup.Purchase_Order__r.Vendor_Account_Name__r.Name;
                        }
                    }
                    
                }
                if(con != null && con.Email != null && mapShipGroup.get(con.Email) != null)
                	shipGroupsP = mapShipGroup.get(con.Email);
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