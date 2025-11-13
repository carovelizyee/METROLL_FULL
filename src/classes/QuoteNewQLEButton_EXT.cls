public class QuoteNewQLEButton_EXT {
    public integer step {get;set;}
    public Quote_Line_Estimate__c quoteline {get;set;}
    public Id recordId;
    public String warning {get;set;}
    public List<selectOption> qleRecordTypes {get;set;}
    public String recordTypeId {get;set;}
    public map<String,String> RecordTypeDesc {get;set;}
    public String gotItText {get;set;}
    public String availableInventory {get;set;}
    public QuoteNewQLEButton_EXT(ApexPages.StandardController controller){
        recordId = controller.getId();
        step = 0;
        recordTypeId = '';
        gotItText = '';
        quoteline = new Quote_Line_Estimate__c();
        quoteline.Quote__c = recordid;
        quoteline.Length_Fraction_of_Inches__c = '0';
        qleRecordTypes = new List<selectOption>(); 
        RecordTypeDesc = new map<String,String>();
        //qleRecordTypes.add(new selectOption('', '- None -')); 
        for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Quote_Line_Estimate__c']) { 
            if(rt.Name == 'LENGTHxQTY'){
                recordTypeId = rt.id;
            }
            qleRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
            RecordTypeDesc.put(rt.name,rt.Description);
        }
        
        
    }
    public void step1(){
        step = 1;
        quoteline.RecordTypeId = (Id)recordTypeId;
        
    }
    public pagereference step2(){
        step = 2;
        Id prodId = quoteline.Product__c;
        Decimal qtyOnQLE = 0;
        if(quoteline.Quote_Quantity__c != null && quoteline.Quote_Quantity__c != 0){
            qtyOnQLE = quoteline.Quote_Quantity__c;
        } else {
            Decimal Num_Qty_of_Pieces = quoteline.Num_Qty_of_Pieces__c == null ? 0 : quoteline.Num_Qty_of_Pieces__c;
            Decimal Length_Inches = quoteline.Length_Inches__c == null ? 0 : quoteline.Length_Inches__c;
            Decimal Length_Feet = quoteline.Length_Feet__c == null ? 0 : quoteline.Length_Feet__c;
            qtyOnQLE = Num_Qty_of_Pieces * (Length_Feet + (Length_Inches/12) );
            quoteline.Length_Feet__c = quoteline.Length_Feet__c == null ? 0 : quoteline.Length_Feet__c;
            quoteline.Length_Inches__c = quoteline.Length_Inches__c == null ? 0 : quoteline.Length_Inches__c;
        }
        //Material__c.LF_Metroll_After_ALL_WO__c:SUM + Material__c.LF_Ready_to_Ship_Distant__c:SUM + Material__c.LF_Ready_to_Ship_Local__c:SUM
        Product2 prod = [SELECT id, Total_LF_Available__c,Raw_Material_Assigned__c,Raw_Material_Assigned__r.LF_Metroll_After_ALL_WO__c,Total_LF__c,Requires_Roof_Pitch__c,
                         Raw_Material_Assigned__r.Total_Inventory_Available_to_Sell__c,Raw_Material_Assigned__r.LF_Ready_to_Ship_Local__c FROM Product2 WHERE id =: prodid];
        if(prod.Requires_Roof_Pitch__c && quoteline.Roof_Pitch__c == null){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must enter a roof pitch.'));
            step = 1;
            return null;
        }
        if(prod.Raw_Material_Assigned__c != null){
            Decimal totalAvailable = prod.Total_LF__c;
            if(totalAvailable < qtyOnQLE){
                step = 3;
                quoteline.Bypassed_Inventory_Warning__c = Date.today();
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Not enough inventory to cover this quote!'));
                availableInventory ='Available Inventory: '+ totalAvailable+' LF';
                return null;
                
            }
        }
        if(!test.isRunningTest())
        	insert quoteline;
        return new PageReference('/'+ recordId);
    }
    public pagereference step2Reset(){
        step = 2;
        Id prodId = quoteline.Product__c;
        Decimal qtyOnQLE = 0;
        if(quoteline.Quote_Quantity__c != null && quoteline.Quote_Quantity__c != 0){
            qtyOnQLE = quoteline.Quote_Quantity__c;
        } else {
            Decimal Num_Qty_of_Pieces = quoteline.Num_Qty_of_Pieces__c == null ? 0 : quoteline.Num_Qty_of_Pieces__c;
            Decimal Length_Inches = quoteline.Length_Inches__c == null ? 0 : quoteline.Length_Inches__c;
            Decimal Length_Feet = quoteline.Length_Feet__c == null ? 0 : quoteline.Length_Feet__c;
            qtyOnQLE = Num_Qty_of_Pieces * (Length_Feet + (Length_Inches/12) );
            quoteline.Length_Feet__c = quoteline.Length_Feet__c == null ? 0 : quoteline.Length_Feet__c;
            quoteline.Length_Inches__c = quoteline.Length_Inches__c == null ? 0 : quoteline.Length_Inches__c;
        }
        //Material__c.LF_Metroll_After_ALL_WO__c:SUM + Material__c.LF_Ready_to_Ship_Distant__c:SUM + Material__c.LF_Ready_to_Ship_Local__c:SUM
        Product2 prod = [SELECT id, Total_LF_Available__c,Raw_Material_Assigned__c,Raw_Material_Assigned__r.LF_Metroll_After_ALL_WO__c,Total_LF__c,
                         Raw_Material_Assigned__r.Total_Inventory_Available_to_Sell__c,Raw_Material_Assigned__r.LF_Ready_to_Ship_Local__c FROM Product2 WHERE id =: prodid];
        if(prod.Raw_Material_Assigned__c != null){
            Decimal totalAvailable = prod.Total_LF__c;
            if(totalAvailable < qtyOnQLE){
                step = 3;
                quoteline.Bypassed_Inventory_Warning__c = Date.today();
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'The product only has '+ totalAvailable +' available.'));
                return null;
                
            }
        }
        if(!test.isRunningTest())
        	insert quoteline;
        step = 0;
        quoteline = new Quote_Line_Estimate__c();
        quoteline.Quote__c = recordid;
        qleRecordTypes = new List<selectOption>(); 
        RecordTypeDesc = new map<String,String>();
        //qleRecordTypes.add(new selectOption('', '- None -')); 
        for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Quote_Line_Estimate__c']) { 
            qleRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
            RecordTypeDesc.put(rt.name,rt.Description);
        }
        recordTypeId = '';
        gotItText = '';
        return null;
    }
    public pagereference completed(){
        if(gotItText != label.Inventory_Bypass_Text ){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must acknowledge the warning by typing "'+label.Inventory_Bypass_Text+'" into the text box.'));
        } else {
            if(!test.isRunningTest())
            	insert quoteline;
            return new PageReference('/'+ recordId);
        }
        return null;
    }
    
    public void completedReset(){
        if(gotItText != label.Inventory_Bypass_Text ){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'Must acknowledge the warning by typing "'+label.Inventory_Bypass_Text+'" into the text box.'));
        } else {
            if(!test.isRunningTest())
            	insert quoteline;
            step = 0;
            quoteline = new Quote_Line_Estimate__c();
            quoteline.Quote__c = recordid;
            qleRecordTypes = new List<selectOption>(); 
            RecordTypeDesc = new map<String,String>();
            //qleRecordTypes.add(new selectOption('', '- None -')); 
            for (RecordType rt : [select Id,Name,Description from RecordType where sObjectType='Quote_Line_Estimate__c']) { 
                qleRecordTypes.add(new selectOption(rt.Id, rt.Name)); 
                RecordTypeDesc.put(rt.name,rt.Description);
            }
            recordTypeId = '';
            gotItText = '';
        }
    }
}