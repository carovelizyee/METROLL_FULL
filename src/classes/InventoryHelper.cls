public with sharing class InventoryHelper {
    @AuraEnabled
    public static  list<internalData> getData(){
       list <inventory_data__c> invData = [select 
       id, 
       name, 
       item__c, 
       simplified_name__c,
       Reorder_Amount__c, 
       minimum_at_metroll_floor__c,  
       material_record_type__c, 
       coil_color__c, 
       coil_width__c, 
       coil_substrate__c, 
       text_filter__c, 
       coil_gauge__c,
       average_monthly__c,
       reorder__c 
       from inventory_data__c]; 

       list<internalData> idata = new list<internalData>();
       for(inventory_data__c invD: invData){
        idata.add(inventoryHelper.generateDataFromInventoryRecord(invD));
       }
       system.debug('-----'+idata.size());
       return idata;
    }
    @AuraEnabled
    public static list<internalData> getDataRecords(){
        list<internalData> toReturn = new list<internalData>();
        try {
            list<inventoryinternaldata__c> dataToProcess = [
                select id, 
                act__c,
                amountToRelease__c,
                amountToReorder__c,
                availableAfter60__c,
                availableDistant__c,
                availablein30days__c,
                availablein60days__c,
                averagemonthstock__c,
                lfAtMetroll__c,
                color__c,
                currentlyAvailableToMetroll__c,
                delayed__c,
                fullname__c,
                name,
                pendingProduction__c,
                readyToShipLocal__c,
                release__c,
                reorder__c,
                minimum_at_metroll_floor__c,
                reorderAmount__c,
                total__c,
                simplified_name__c,
                totalsWoWorkingOrders__c
                from InventoryInternalData__c
            ];
            
            for(inventoryInternalData__c id:Datatoprocess){
                internalData ind = new internalData();
                ind.act=id.act__c;
        ind.amountToRElease=id.amountToRelease__c;
        ind.amountToReorder=id.amountToReorder__c;
        ind.availableAfter60=id.availableAfter60__c;
        ind.availableDistant=id.availableDistant__c;
        ind.availablein30Days=id.availablein30Days__c;
        ind.availablein60Days=id.availablein60Days__c;
        ind.averagemonthStock=id.averageMonthStock__c;
        ind.color=id.color__c;
        ind.currentlyAvailableToMetroll=id.currentlyAvailableToMetroll__c;
        ind.delayed=id.delayed__c;
        ind.fullName=id.fullname__c;
        ind.minimumAtMetrollFloor = id.minimum_at_metroll_Floor__c;
        ind.name = id.name;
        ind.pendingproduction=id.pendingProduction__c;
        ind.readytoShipLocal=id.readyToshipLocal__c;
        ind.release=id.release__c;
        ind.reorder= id.reorder__c;
        ind.reorderAmount=id.reorderAmount__c;
        ind.total=id.total__c;
        ind.totalsWoWorkingOrders=id.totalsWoWorkingOrders__c;
        ind.simplifiedName =id.simplified_name__c;
        ind.lfAtMetroll=id.lfAtMetroll__c;
        toReturn.add(ind);
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return toReturn;
    }
    @AuraEnabled
    public static  list<internalData> getData2(list<inventory_data__c> invData){
       

       list<internalData> idata = new list<internalData>();
       for(inventory_data__c invD: invData){
        idata.add(inventoryHelper.generateDataFromInventoryRecord(invD));
       }
       list<inventoryInternalData__c> inv = new list<inventoryInternalData__c>();
       for(internalData id:idata){
        inventoryInternalData__c ind = new inventoryInternalData__c();
        ind.act__c=id.act;
        ind.amountToRElease__c=id.amountToRelease;
        ind.amountToReorder__C=id.amountToReorder;
        ind.availableAfter60__c=id.availableAfter60;
        ind.availableDistant__C=id.availableDistant;
        ind.availablein30Days__c=id.availablein30Days;
        ind.availablein60Days__c=id.availablein60Days;
        ind.averagemonthStock__c=id.averageMonthStock;
        ind.color__c=id.color;
        ind.currentlyAvailableToMetroll__c=id.currentlyAvailableToMetroll;
        ind.delayed__c=id.delayed;
        if(id.fullName.length()>250){
           ind.fullName__c=id.fullname.substring(0,240);
        }
        else{
            ind.fullName__c = id.fullName;
        }
        ind.name = id.name;
        ind.pendingproduction__c=id.pendingProduction;
        ind.readytoShipLocal__c=id.readyToshipLocal;
        ind.release__c=id.release;
        ind.reorder__c= id.reorder;
        ind.reorderAmount__c=id.reorderAmount;
        ind.total__c=id.total;
        ind.totalsWoWorkingOrders__C=id.totalsWoWorkingOrders;
        ind.Minimum_at_Metroll_Floor__c = id.minimumAtMetrollFloor;
        ind.simplified_name__c = id.simplifiedName;
        ind.lfAtMetroll__c =id.lfAtMetroll;
        





        inv.add(ind);

       }
       insert inv;
       system.debug('-----'+idata.size());
       return idata;
    }
    
    public static internalData generateDataFromInventoryRecord(Inventory_Data__c idata){
        string queryGenerated = 'select id, name, LF_Ready_to_Ship_Distant__c, MFx_LF_on_Order_Consignment__c, LF_Metroll_After_ALL_WO__c,MFx_LF_on_Order__c, LF_Ready_to_Ship_Local__c, (select id, date_expected__c,Calculated_Linear_Ft_on_Order__c from po_line_items__r  where recordtype.name = \'coil\' and status__c =\'Pending Production\'  ) from Material__c Where ';
        string color = idata.coil_color__c;
        string recordtypename = idata.material_record_type__c;
        list<string> coilSubstrate = idata.coil_substrate__c.split(';');
        list<string> coilGauges = idata.coil_gauge__c.split(';');
        list<string> coilWidth = idata.coil_width__c.split(';');
        string textFilter = idata.text_filter__c;
        if(recordtypename!=null && recordtypename !=''){
            queryGenerated = queryGenerated+ 'recordtype.name =\''+recordtypename+'\' ';
        }
        if(coilSubstrate!=null&&coilSubstrate.size()>0){
            queryGenerated = queryGenerated +'and coil_substrate__c in:coilSubstrate ';
        }
        if(color!=null && color!=''){
            queryGenerated = queryGenerated + 'and coil_color__c =\''+color+'\' ';
        }
        if(coilwidth!=null && coilwidth.size()>0){
            queryGenerated = queryGenerated +'and coil_width__c in:coilWidth ';   
        }
        if(coilGauges!=null && coilGauges.size()>0){
            queryGenerated = queryGenerated + 'and coil_gauge__c in:coilGauges ';
        }
        if(textfilter!=null&&textFilter!=''){
            queryGenerated = queryGenerated + textFilter;
        }
        system.debug(queryGenerated);
         list<material__c> materials = database.query(queryGenerated);
         list<string> materialNames = new list<string>();
         for(material__c mat:materials){
            materialNames.add(mat.name);
         }
         list<string> fuzzyMatches = new list<string>{'%utility%','%toll%','%scrap%'};
         list<string> wostatus = new list<string>{'', 'Pending Work Order', 'Work Order Created'};
         list<order_line_item__c> orderLineItems =[
            select id, 
            order_line_wo_status__c, 
            valMaterialRecordTypeForWorkOrder__c,
            Raw_material_assigned__c,
            Qty_Ordered__c,
            valMaterialID__r.Material_Description__c from order_line_item__c
            where valMaterialRecordTypeForWorkOrder__c = 'manufactured'
            and order_line_wo_status__c in:wostatus
            and (order__r.Skip_in_Inventory_count__c =true 
            or order__r.ACT_Order__c=true or order__r.delayed__c=true) and 
            (Not valMaterialID__r.Material_Description__c  like :fuzzyMatches)
            and Raw_Material_Assigned__c in:materialNames
         ];
         internalData toReturn = new internalData();
        toReturn.minimumAtMetrollFloor = idata.minimum_at_metroll_Floor__c;
        toReturn.reorderAmount = idata.reorder_amount__c;
        toReturn.color = idata.coil_color__c;
        toReturn.name = iData.name;
        toReturn.availabledistant = 0;
        toReturn.currentlyAvailabletoMetroll=0;
        toReturn.pendingProduction = 0;
        toReturn.lfAtMetroll = 0;
        toReturn.readyToShipLocal=0;
        toReturn.fullName = idata.coil_substrate__c + '-' +idata.coil_width__c+' ' + idata.coil_substrate__c + ' ' + idata.coil_gauge__c;
        toReturn.simplifiedName = idata.simplified_name__c;

        for(material__c mat:materials){
            if(mat.LF_Ready_to_Ship_Distant__c!=null){
            	toReturn.availableDistant = toReturn.availableDistant + mat.LF_Ready_to_Ship_Distant__c;
            }
            toReturn.currentlyAvailableToMetroll += mat.lf_ready_to_ship_Distant__c + mat.LF_ready_to_ship_local__c + mat.LF_Metroll_After_ALL_WO__c;
            toReturn.pendingProduction += mat.mfx_lf_on_order__c + mat.mfx_lf_on_order_consignment__c;
            toReturn.lfAtMetroll += mat.lf_metroll_after_all_WO__c;
            toReturn.readyToShipLocal += mat.LF_Ready_to_Ship_Local__c;
            toReturn.availablein30Days=1;
            toReturn.availableIn60Days=2;
            toReturn.availableAfter60=3;
            for(Po_line_item__c li:mat.po_line_items__r){
              if(li.date_expected__c>date.today()&&li.date_expected__c<date.today()+30){
                    toReturn.availableIn30days += li.Calculated_Linear_Ft_on_Order__c;
              }
              else if(li.date_Expected__c>date.today()+30 && li.date_expected__c<date.today()+60) {
                    toReturn.availableIn60Days+=li.Calculated_Linear_Ft_on_Order__c;
              }
              else if(li.date_Expected__c>date.today()+60) {
                    toReturn.availableAfter60+=li.Calculated_Linear_Ft_on_Order__c;
              }
            }
            
        }
        double totalonHold = 0;
        double totalACT=0;
        double totalDelayed=0;
        if(orderLineItems.size()>0){
            for(Order_Line_Item__c oli:orderLineItems){
                if(oli.order_line_wo_status__c== '' || oli.order_line_wo_status__c =='Pending Work Order'){
                    totalOnHold +=oli.Qty_Ordered__c;
                }
                if((oli.order_line_wo_status__c== 'Work Order Created' || oli.order_line_wo_status__c =='Pending Work Order')&& oli.order__r.ACT_Order__c){
                    totalACT += oli.qty_ordered__C;

                }
                if((oli.order_line_wo_status__c== 'Work Order Created' || oli.order_line_wo_status__c =='Pending Work Order')&& oli.order__r.delayed__c){
                    totalDelayed+= oli.qty_ordered__c;

                }
            }
        }
        
        toReturn.totalsWOworkingOrders = totalOnHold;
        //modify lf@metroll to currentValue - TotalsWOWorkingOrders;
        toReturn.total = toreturn.pendingProduction + toReturn.currentlyAvailabletoMetroll;// toReturn.currentlyAvailabletoMetroll+toReturn.pendingProduction + toReturn.lfatmetroll + toReturn.readyToShipLocal;
        toReturn.averageMonthStock = toReturn.total/idata.average_monthly__c;
        toReturn.ACT=totalAct;
        toReturn.delayed=totalDelayed;
        if(toReturn.total - iData.reorder__c<0){
            toReturn.reorder = 'Yes';
            toReturn.amountToReorder = toReturn.total - idata.reorder__c;
        }
        else{
            toReturn.reorder= 'No';
            toReturn.amountToReorder = 0;
        }
        toReturn.amountToRelease = toReturn.lfAtMetroll - toReturn.totalsWOworkingOrders + toReturn.act + toReturn.delayed - iData.minimum_at_metroll_Floor__c;
        if(toReturn.amountToRelease<0){
            toReturn.release = 'Yes';
        }
        else{
            toReturn.Release='No';
        }
        return toReturn;

        //releaseAnalysis
        //amounttoRelease = currentStock -OrdersWoWorder + act + delayed - Min @ metroll Floor
        // if amountToRelease>0 yes


    }
     public class internalData{
        @AuraEnabled 
        public string simplifiedName{get;set;}
        @AuraEnabled 
        public double amountToRelease{get;set;}
        @AuraEnabled 
        public string release {get;set;}
        @AuraEnabled 
        public double delayed{get;set;}
        @AuraEnabled 
        public double ACT{get;set;}
        @AuraEnabled
        public double minimumAtMetrollFloor{get;set;}
        @AuraEnabled
        public double reorderAmount{get;set;}
        @AuraEnabled
        public string color{get;set;}
        @AuraEnabled
        public string name{get;set;}
        @AuraEnabled
        public double availableDistant{get;set;}
        @AuraEnabled
        public double currentlyAvailabletoMetroll{get;set;}
        @AuraEnabled
         public double pendingProduction{get;set;}
         @AuraEnabled
         public double lfAtMetroll{get;set;}
         @AuraEnabled
         public double readyToShipLocal{get;set;}
         @auraEnabled 
         public string fullName {get;set;}
         @auraEnabled 
         public double Total{get;set;}
         @auraEnabled 
         public double averageMonthStock{get;set;}
         @auraEnabled 
         public string reorder{get;set;}
         @auraEnabled 
         public double amountToReorder{get;set;}
         @auraEnabled
         public double totalsWOworkingOrders{get;set;}
         @auraEnabled 
         public double availablein30days{get;set;}
         @auraEnabled 
         public double availablein60days{get;set;}
         @auraEnabled 
         public double availableAfter60{get;set;}
         
         
         

    }
    @auraEnabled 
    public static void internalDataExecuteBatch(){
        list<inventoryInternalData__c> iData = [select id from inventoryInternalData__c];
        if(idata.size()>0){
            database.delete(idata);
        }
        database.executeBatch(new InventoryDataBatch(), 1);
    }

}