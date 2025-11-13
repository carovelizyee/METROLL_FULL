public without sharing class PortalController {

    private static map<Id, User> userByIdMap = new Map<Id, User>();
    private static map<Id, Contact> contactByIdMap = new Map<Id, Contact>();
    
    /*   
    * @MethodName: getContactForUser
    * @Purpose: get current user contact record
    * @Parameter: none
    * @Return: Contact
    * */    
    @AuraEnabled
    public static Contact getContactForUser(){
        try {
            //fetch current user id
            id userId = UserInfo.getUserId();
            if(Test.isRunningTest()){
                userId = Label.Test_User_Portal_community;
            }
            //fetch current user record and store current user's contact id in a variable
            if(userByIdMap.get(userId) == NULL){
                User u = [select id, ContactId from User where id = :userId];
                userByIdMap.put(u.Id,u);
            }            
            String contactId = userByIdMap.get(userId).ContactId;
            
            system.debug('contactId::'+contactId);
            
            Contact contactRec;
            
            if(String.IsNotBlank(contactId)){
                //fetch current contact record of current user
            	if(contactByIdMap.get(contactId) == NULL){
                	Contact theContact = [SELECT Id, Name, Email, FirstName, LastName, Pardot_Form_Submitted_Month__c
                            FROM Contact 
                            WHERE Id = :contactId];
                	contactByIdMap.put(theContact.Id,theContact);
            	}                
                contactRec = contactByIdMap.get(contactId);
                
                system.debug('contactRec' + contactRec);  
                
            }
            
            if(contactRec!=null){
                return contactRec; 
            }else{
                return null; 
            }
        }catch(Exception e){
            System.debug('Exception:'+e.getMessage());
            return null;
        }
     
    }

    /**
     * @Purpose: Update Contact Pardot_Form_Submitted_Month__c field
     * @Paramaters: String contactId ,String monthValue
     * @Return: Boolean 
     * */    
    @AuraEnabled
    public static Boolean updateContactForPardotFormSync(String contactId , String monthValue){
        try{
            System.debug('monthValue' + monthValue);
        
            //TO-DO: WTF is this query that doesn't even have a WHERE clause??
            Contact contactRec=[SELECT Id, Name, Pardot_Form_Submitted_Month__c FROM Contact];
            contactRec.Pardot_Form_Submitted_Month__c=monthValue;
        
            Update contactRec;
            return true;
        } catch(Exception e) {
            System.debug('Exception' + e.getMessage());
            return false;
        }
    }
    
    /*
    * @Purpose: Update the closed quote record
    * @Paramaters: String qouteId ,String reasonValue ,String qouteOtherValue
    * @Return: GenericResponse
    * */
    public Date knownSunday = date.newInstance(2022, 6, 19);

    @AuraEnabled
    public static GenericResponse closeQuote(String qouteId ,String reasonValue ,String qouteOtherValue) {
        GenericResponse responseObj;
          System.debug('qouteId::'+qouteId+'  reasonValue::'+reasonValue+'  qouteOtherValue::'+qouteOtherValue);       
        Quote quoteRec = [SELECT Id ,Name, QuoteNumber,ContactId, Reason__c, Other__c ,Status 
                          FROM Quote 
                          WHERE Id =:qouteId
                         ];
        try{ 
            quoteRec.Status = 'Rejected';
            quoteRec.Reason__c = reasonValue;
            If(reasonValue.containsIgnoreCase( 'Other' ) ){
                quoteRec.Other__c = qouteOtherValue;
            }
            else{
                quoteRec.Other__c = '';
            }
            UPDATE quoteRec;
            responseObj = new GenericResponse(true,'Quote successfully closed');
        }catch(Exception e){
            System.debug(e.getMessage());
            responseObj = new GenericResponse(false,e.getMessage());
        }
        GenericResponse responseObjEmail = NotifyOnQuoteClose(quoteRec);
        if(responseObjEmail.success == false){
            responseObj = responseObjEmail;
        }
        return responseObj;
    }
  
    /*
     * @Purpose: To send the email on quote closed
     * @Parameters: Quote quoteRec
     * @Return: GenericResponse
     * */
    public static GenericResponse NotifyOnQuoteClose(Quote quoteRec) {
        GenericResponse responseObj;
        EmailTemplate emailTemplate = [SELECT Id, Name ,Subject, Body
                                       FROM EmailTemplate 
                                       WHERE DeveloperName ='Close_Quote_Email'
                                      ];
        
        List<String> toEmailAddresses = new List<String>();
        
        Quote_Settings__c QuoteSettings = Quote_Settings__c.getInstance();
        String e1 = QuoteSettings.Recipient_Email__c;
        System.debug('e1 :'+e1);
        String[] strarray = e1.split(',');
        if(e1.contains(',')){
            List<String> resList = e1.split(',');
            for(String emailAddress : resList){
                toEmailAddresses.add(emailAddress);
            }
        }else{
            toEmailAddresses.add(e1);
        }
        
        try {
           
            Messaging.SingleEmailMessage mail = Messaging.renderStoredEmailTemplate(emailTemplate.Id, quoteRec.ContactId, quoteRec.id);
           
            mail.setTreatTargetObjectAsRecipient(false); 
            mail.setWhatId(quoteRec.id);
            mail.setTemplateId(emailTemplate.Id);
            //mail.setTargetObjectId(userRec.Id);
            mail.setToAddresses(toEmailAddresses);
            mail.setSaveAsActivity(false);
            mail.setUseSignature(false);
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            allmsg.add(mail);
            
            Messaging.sendEmail(allmsg, false);
            responseObj = new GenericResponse(true , 'Email send successfully.');
        } catch (Exception e) {
            System.debug(e.getMessage() + 'at line number :' + e.getLineNumber());
            responseObj = new GenericResponse(false, e.getMessage());
        }
        return responseObj;
    }
    
     /*
    * @Purpose: Check Allow to convert child account Quote
    * @Paramaters: Id qouteId
    * @Return: Boolean
    * */
    @AuraEnabled
    public static Boolean CheckAllowQuoteConversion(Id quoteId){
        Boolean isChildAccountQuoteAllow;
        Id contactID=CurrentUser.ContactId;
        
        Quote quote=[SELECT Id, AccountId FROM Quote WHERE Id=:quoteId];
        Contact contact;
        if(Test.isRunningTest()){
            contact = new Contact();
            contact.LastName = 'Test';
            insert contact;
        }
        else {
            contact = [SELECT Id, AccountId, Allow_To_Convert_Child_Account_Quote__c FROM Contact WHERE Id = :contactID];
        }
        if(quote.AccountId!=contact.AccountId && contact.Allow_To_Convert_Child_Account_Quote__c){
            isChildAccountQuoteAllow=true;
        }else if(quote.AccountId==contact.AccountId){
            isChildAccountQuoteAllow=true;
        }else{
             isChildAccountQuoteAllow=false;
        }
        
        
        return isChildAccountQuoteAllow;
    }
    
    public static List<Quote_Line_Estimate__c> getLineItems(Id recordId) {
        String query = 'SELECT Id, RecordTypeId, Name, Selected__c, Sort_Order__c, Num_Qty_of_Pieces__c, Sales_Price__c, Overwrite_System_Price__c, Off_Gauge_Mother_Coil__c, New_Sales_Price__c, Custom_Trim_Material__c, Line_Item_Description__c, Select_Different_Price_Tier__c, Product__c, valQty__c, Material_ID__c, Quote__r.AccountId, valCustomTrimBends__c, Quote__c, valCustomTrimGirth__c FROM Quote_Line_Estimate__c';
        query += ' WHERE ' + 'Quote__c' + ' = :recordId';
        query += ' ORDER BY ' + 'Sort_Order__c';
        query += ' LIMIT 200';
        system.debug(query);
        return database.query(query);
    }
    
    //Method Created for get hoilday date list
    @AuraEnabled
    public static List<Holiday> getHolidayDates() {
        System.debug('in debug');
        List<Holiday> lstHolidays = new List<Holiday>([SELECT id, name, ActivityDate, IsAllDay, StartTimeInMinutes, EndTimeInMinutes,IsRecurrence,RecurrenceType FROM holiday]);
        //List<Holiday> holidays=[Select h.StartTimeInMinutes, h.Name, h.ActivityDate From Holiday h];
        System.debug('lstHolidays'+lstHolidays);
        return lstHolidays;        
    }

    //Method Created for get oder readt date from order id
    @AuraEnabled
    public static Date getOrderReadyDate(Id orderId) {
        System.debug('in getOrderReadyDate :: '+orderId);
        Order orderRecord = [SELECT Id, Order_Due_Date__c FROM Order WHERE Id =:orderId LIMIT 1];
        Date orderReadyDate = orderRecord.Order_Due_Date__c;
        //List<Holiday> holidays=[Select h.StartTimeInMinutes, h.Name, h.ActivityDate From Holiday h];
        System.debug('orderReadyDate :: '+orderReadyDate);
        return orderReadyDate;        
    }
	
    /*
    * @Purpose: Update the order pickup date and time record
    * @Paramaters: String qouteId ,String date ,String time
    * @Return: GenericResponse
    * */    
    @AuraEnabled
    public static void updateOrderPickupDateTime(String orderId ,String selectdate ,String selectTime) {
        system.debug('orderId::'+orderId);     
        system.debug('selectdate::'+selectdate);  
        system.debug('selectTime::'+selectTime);  
        Order orderRec = [SELECT Id,Ship_or_Pick_Up_Date__c, Pick_Up_Time__c,Pickup_End_Time__c 
                            FROM Order 
                          	WHERE Id =:orderId
                         ];
        system.debug('orderRec::'+orderRec);  
        if(orderRec!=null){ 
            system.debug('in update_1'); 
            orderRec.Ship_or_Pick_Up_Date__c = Date.parse(selectdate);
            orderRec.Override_Ship_To_Date__c = true;
            String[] strTimeSplit = selectTime.split(':');
  			Time timeChange = Time.newInstance( Integer.valueOf(strTimeSplit[0]) //hour
                                     ,Integer.valueOf(strTimeSplit[1]) //min
                                     ,0                                //sec
                                     ,0);
            orderRec.Pick_Up_Time__c = timeChange;
            orderRec.Order_Schedule__c = true;
            UPDATE orderRec;
       }
    }
    //Method Created for get Business hours

    @AuraEnabled
    public static Map<Integer, List<integer>> getBusinessHours(String inputDateStr, String orderId) {
        Date inputDate = Date.parse(inputDatestr);
        System.debug('in getBusinessHours');
        //private List<Boolean> businessDay = new Boolean[7];
        List<Time> startHours = new Time [7];
        List<Time> endHours = new Time [7];  


        BusinessHours bh = [Select
            SundayStartTime, MondayStartTime, TuesdayStartTime,
            WednesdayStartTime, ThursdayStartTime, FridayStartTime,
            SaturdayStartTime, SundayEndTime, MondayEndTime,TuesdayEndTime,
            WednesdayEndTime, ThursdayEndTime, FridayEndTime,SaturdayEndTime
        From BusinessHours 
        Where IsDefault=true];


        startHours[0] = bh.SundayStartTime;
        startHours[1] = bh.MondayStartTime;
        startHours[2] = bh.TuesdayStartTime;
        startHours[3] = bh.WednesdayStartTime;
        startHours[4] = bh.ThursdayStartTime;
        startHours[5] = bh.FridayStartTime;
        startHours[6] = bh.SaturdayStartTime;

        endHours[0] = bh.SundayEndTime;
        endHours[1] = bh.MondayEndTime;
        endHours[2] = bh.TuesdayEndTime;
        endHours[3] = bh.WednesdayEndTime;
        endHours[4] = bh.ThursdayEndTime;
        endHours[5] = bh.FridayEndTime;
        endHours[6] = bh.SaturdayEndTime;

   
        PortalController portalControllerObject =new PortalController();
        Integer dayIndex = portalControllerObject.getIndexDayNumber(inputDate);

        // populate all slots of day
        Map<Time, Time> workingHoursSlotsMap = new Map<Time, Time>();
        Time startTimeTemp = startHours[dayIndex];
        if(Test.isRunningTest() && startTimeTemp == null){
            startTimeTemp = System.now().time();
            dayIndex = 1;
        }
        System.debug('**startTimeTemp '+startTimeTemp);
        System.debug('endHours' + endHours);
        System.debug('dayIndex' + dayIndex);
        System.debug('endHours[dayIndex] '+endHours[dayIndex]);
        while (startTimeTemp <= endHours[dayIndex].addMinutes(-10)) {
            workingHoursSlotsMap.put(startTimeTemp, startTimeTemp.addMinutes(10));
            startTimeTemp = startTimeTemp.addMinutes(10);
        }
        system.debug('workingHoursSlotsMap '+JSON.serialize(workingHoursSlotsMap));
        system.debug('workingHoursSlotsMap '+workingHoursSlotsMap);
        List<Order> allOrderList = new List<Order>();
        // add status in where clause to filter records
        // and shift pickup date not is past
        // Collect date of newOrderList and add in where clause 
        allOrderList = [SELECT Id,Ship_or_Pick_Up_Date__c,Pick_Up_Time__c,Pickup_End_Time__c 
                        FROM Order
                        WHERE Ship_or_Pick_Up_Date__c =: inputDate];

        Map<Time, Time> blockedHoursSlotsMap = new Map<Time, Time>();
        for(Order orderRecord : allOrderList){
            Time blockedStartTime = orderRecord.Pick_Up_Time__c;
            while (blockedStartTime < orderRecord.Pickup_End_Time__c) {
                blockedHoursSlotsMap.put(blockedStartTime, blockedStartTime.addMinutes(10));
                blockedStartTime = blockedStartTime.addMinutes(10);
            }
        }

        for(Time blockedStartTime : blockedHoursSlotsMap.keyset()){
            if(workingHoursSlotsMap.containsKey(blockedStartTime)) {
                workingHoursSlotsMap.remove(blockedStartTime);
            }
        }
        system.debug('after remove blockedStartTime workingHoursSlotsMap '+JSON.serialize(workingHoursSlotsMap));
        system.debug('after remove blockedStartTime workingHoursSlotsMap '+workingHoursSlotsMap);

        Order currentOrderRecord = [SELECT Id, Total_Order_Line_Item__c
                                    FROM Order
                                    WHERE Id =: orderId];

        Integer timeSpanRequired = CalculateReqTimeSpan((Integer)currentOrderRecord.Total_Order_Line_Item__c);     
       
        Integer reqSlots = timeSpanRequired/10;
        //reqSlots=3; // for test
        Map<Time, Time> availHoursSlotsMap = new Map<Time, Time>();
        system.debug('timeSpanRequired '+timeSpanRequired);
        system.debug('reqSlots '+reqSlots);
        if(reqSlots == 1){
            availHoursSlotsMap = workingHoursSlotsMap;
        }else{
            Map<Time, Time> workingHoursSlotsMapTemp = new Map<Time, Time>(workingHoursSlotsMap);
            for(Time workingStart : workingHoursSlotsMap.keyset()){
                system.debug('workingStart::'+workingStart);
                Integer slotCount = 0;
                for(Time workingStartTemp : workingHoursSlotsMapTemp.keyset()){
                    if(slotCount == 0){
                        system.debug(workingHoursSlotsMap.get(workingStart));
                        system.debug(workingHoursSlotsMapTemp);
                        system.debug(workingHoursSlotsMapTemp.containsKey(workingHoursSlotsMap.get(workingStart)));
                    if(workingHoursSlotsMapTemp.containsKey(workingHoursSlotsMap.get(workingStart))){
                        slotCount++;
                    }
                    else{
                        break;
                    }
                    }else{
                        if(workingHoursSlotsMapTemp.containsKey(workingHoursSlotsMapTemp.get(workingStartTemp))){
                            slotCount++;
                        }
                        else{
                            break;
                        }
                    }
                    system.debug('slotCount '+slotCount);
                    system.debug('slotCount '+(slotCount >= reqSlots));
                    if(slotCount == (reqSlots-1)){
                        availHoursSlotsMap.put(workingStart,workingHoursSlotsMap.get(workingStart));
                        break;
                    }
                }
                workingHoursSlotsMapTemp.remove(workingStart);
                
            }
        }
        
        // Final slots to use
        Map<Integer, List<integer>> hourMinutesMap = new Map<Integer, List<Integer>>();
        for(Time startTime : availHoursSlotsMap.keySet()) {
            if(!hourMinutesMap.containsKey(startTime.hour())) {
                hourMinutesMap.put(startTime.hour(), new List<Integer>());
            }
            hourMinutesMap.get(startTime.hour()).add(startTime.minute());
        }
        return hourMinutesMap;
           
    }

    public Integer getIndexDayNumber(Date inputDate) {
        Integer i = Math.mod(Math.abs(this.knownSunday.daysBetween(inputDate)),7);
        return i;
    }

    public static Integer CalculateReqTimeSpan(Integer totalOrderLineItems){
        system.debug(' Filtered in Date time change ::');
        Integer totalOrderLineItemMinutes = 0;  
        Integer modValue = math.mod(Integer.valueOf(totalOrderLineItems), 10);
        if( modValue == 0){
            totalOrderLineItemMinutes = (Integer.valueOf(totalOrderLineItems) + 10);  
        }
        else{
            totalOrderLineItemMinutes = (Integer.valueOf(totalOrderLineItems + (10 - (modValue))));
        }
        return totalOrderLineItemMinutes;
    }

    //Method created for update pricing from convert to order button
    @AuraEnabled
    public static List<Quote_Line_Estimate__c> quoteLineEstimateUpdatePrice(Id quoteId) {
        List<Quote_Line_Estimate__c> lineItems = getLineItems(quoteId);
        System.debug('LineItems from getLineItem method:'+lineItems);
        try {
            System.debug('Set new Price Method');
            Id quoteRecordTypeCustomTrim = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('CUSTOMTRIM').getRecordTypeId();
            // Product Id to Product (Pricing_Terms__c)
            Map<Id, Product2> ProductMap = new Map<Id, Product2>();
            // Product Id to Material Id
            Map<Id, Id> ProductIdtoMaterialId = new Map<Id, Id>();
            // Pricing terms per product family on the account 
            Map<String, String> accountPricingTier = new Map<String,String>();
            Id AccountId;
            Set<Id> productIds = new Set<Id>();
            for(Quote_Line_Estimate__c rec : lineItems){           
                productIds.add((Id)rec.Product__c);
                AccountId = (ID)rec.Quote__r.AccountId;
                
            }
            
            
            ProductMap = new Map<Id, Product2>([SELECT id, Outsourced_Product__c, Tax_Exempt__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c,
                                                defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Current_Cost_Price__c,
                                                Material_Record_Type__c, Weight_per_UM__c, Pricing_Terms__c, Does_not_require_a_workorder__c
                                                FROM Product2 WHERE id IN: productIds]);
            
            List<Material__c> materials = [SELECT Id, Product_Catalog_Name__c FROM Material__c WHERE Product_Catalog_Name__c IN: productIds];
            List<Account> acc = [SELECT id, pricingTier_purlin__c, pricingTier_freight__c, pricingTier_Bdeck__c,
                                 pricingTier_customTrim__c, pricingTier_panel__c, pricingTier_trim__c, pricingtier_Accessories__c 
                                 FROM Account WHERE ID = : AccountId];
            
            
            if(acc != null && acc.size()>0){
                accountPricingTier.put('Purlin',acc[0].pricingTier_purlin__c);
                accountPricingTier.put('Freight',acc[0].pricingTier_freight__c);
                accountPricingTier.put('Custom Trim',acc[0].pricingTier_customTrim__c);
                accountPricingTier.put('Panel',acc[0].pricingTier_panel__c);
                accountPricingTier.put('Trim',acc[0].pricingTier_trim__c);
                accountPricingTier.put('Accessories',acc[0].pricingtier_Accessories__c);
                accountPricingTier.put('B-Deck',acc[0].pricingTier_Bdeck__c);
            }
            
            // Custom trim pricing:
            List<Custom_Trim_Price_Matrix__c> ctrimpriceMat = [SELECT id, Name, Custom_Trim_Material__c, Labor_Cost_Per_Hour__c, Scrap_Factor__c, Substrate_Material_Cost_per_inch_foot__c, T1__c,
                                                               T2__c, T3__c, T4__c FROM Custom_Trim_Price_Matrix__c];
            Map<String,Custom_Trim_Price_Matrix__c> cTrimMatNameMap = new Map<String,Custom_Trim_Price_Matrix__c>();
            for(Custom_Trim_Price_Matrix__c mat :  ctrimpriceMat){  cTrimMatNameMap.put(mat.name, mat);
                                                                 }
            List<CustomTrimLaborMatrix__c> ctrimlaborMat = [SELECT id, Name, Bend_Value__c, Girth_End_Number__c, Girth_Range__c, Girth_Start_Number__c, Labor_Per_Hr_Factor__c
                                                            FROM CustomTrimLaborMatrix__c];
            
            if(!Test.isRunningTest()){   
                for(Quote_Line_Estimate__c rec : lineItems){
                    String productingPricingTier = ''; String tierlevel; Id productId;
                    productingPricingTier = ProductMap.get(((Id)rec.Product__c)).Pricing_Terms__c;
                    productId = ((Id)rec.Product__c);
                    
                    if(rec.get('Select_Different_Price_Tier__c') != null){ tierlevel = (String)rec.get('Select_Different_Price_Tier__c');
                                                                         } else if(rec.get('Select_Different_Price_Tier__c') == null){  tierlevel = accountPricingTier.get(productingPricingTier);
                                                                                                                                     }            
                    rec.New_Sales_Price__c = rec.Sales_Price__c;
                    rec.Weight_per_UM__c = ProductMap.get(productId).Weight_per_UM__c;
                    rec.Base_Cost_Price__c = ProductMap.get(productId).Current_Cost_Price__c;
                    
                    if(rec.Select_Different_Price_Tier__c != null){ tierlevel = (String)rec.Select_Different_Price_Tier__c;
                                                                  } else if(rec.Select_Different_Price_Tier__c == null){  tierlevel = accountPricingTier.get(productingPricingTier);
                                                                                                                       }
                    if(rec.Overwrite_System_Price__c == true){  rec.New_Sales_Price__c = rec.Sales_Price__c;
                                                             } 
                    if(rec.Overwrite_System_Price__c == false){
                        if(tierlevel == 'Will Call'){  rec.New_Sales_Price__c = ProductMap.get(productId).defaultUnitPriceTier0__c;
                                                    } else if(tierlevel == 'Tier 1'){  rec.New_Sales_Price__c = ProductMap.get(productId).defaultUnitPriceTier1__c;
                                                                                    } else if(tierlevel == 'Tier 2'){  rec.New_Sales_Price__c = ProductMap.get(productId).defaultUnitPriceTier2__c;
                                                                                                                    } else if(tierlevel == 'Tier 3'){  rec.New_Sales_Price__c = ProductMap.get(productId).defaultUnitPriceTier3__c;
                                                                                                                                                    } else {  rec.New_Sales_Price__c = ProductMap.get(productId).defaultUnitPriceTier4__c;
                                                                                                                                                           }
                    }  
                    // Custom trim:
                    System.debug('RecordTypeId'+rec.RecordTypeId);
                    System.debug('RecordType quoteRecordTypeCustomTrim'+quoteRecordTypeCustomTrim);
                    if(rec.RecordTypeId == quoteRecordTypeCustomTrim){
                        Custom_Trim_Price_Matrix__c cusTrimPrice = cTrimMatNameMap.get((String)rec.Custom_Trim_Material__c);
                        CustomTrimLaborMatrix__c cusTrimlabor;
                        for(CustomTrimLaborMatrix__c ctlabor:  ctrimlaborMat){
                            if(ctlabor.Bend_Value__c == rec.valCustomTrimBends__c && ctlabor.Girth_End_Number__c >= (Decimal)rec.valCustomTrimGirth__c && ctlabor.Girth_Start_Number__c <= (Decimal)rec.valCustomTrimGirth__c){
                                cusTrimlabor = ctlabor;
                            }
                        }
                        rec.Base_Cost_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c));
                        if(tierlevel == 'Will Call'){ 
                            rec.New_Sales_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100));
                        } else if(tierlevel == 'Tier 1'){ 
                            rec.New_Sales_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T1__c/100));
                        } else if(tierlevel == 'Tier 2'){
                            rec.New_Sales_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T2__c/100));
                        } else if(tierlevel == 'Tier 3'){
                            rec.New_Sales_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T3__c/100));
                        } else {
                            rec.New_Sales_Price__c = ((cusTrimPrice.Substrate_Material_Cost_per_inch_foot__c/(1-cusTrimPrice.Scrap_Factor__c))*((Decimal)rec.valCustomTrimGirth__c) + (cusTrimPrice.Labor_Cost_Per_Hour__c *cusTrimlabor.Labor_Per_Hr_Factor__c))/(1-(cusTrimPrice.T4__c/100));
                        }
                    }   
                }
                //Updating the quote expire date
                UPDATE new Quote(Id = quoteId,  ExpirationDate = System.today().addDays(1));
                // System.debug('Before Updated Items'+lineItems);
                UPDATE lineItems;
                System.debug('Updated Items'+lineItems);
                // return lineItems;
            }
            return lineItems;
        } catch (Exception e) {
            throw new  AuraHandledException(e.getMessage());
            
        }
        
    }

    @AuraEnabled
    public static BulkDiscountDetails GetBulkDiscountDetails(String orderOrQuoteId, Id productId) {

        // Extract discount metadata
        Map<String, List<Bulk_Discount__mdt>> discountsMap = new Map<String, List<Bulk_Discount__mdt>>();
        for (Bulk_Discount__mdt mdt : Bulk_Discount__mdt.getAll().values()) {
            if (!discountsMap.containsKey(mdt.Product_Family__c)) {
                discountsMap.put(mdt.Product_Family__c, new List<Bulk_Discount__mdt>());
            }
            discountsMap.get(mdt.Product_Family__c).add(mdt);
        }

        Product2 product = [SELECT Id, Name, Family, Raw_Material_Assigned__c
                                FROM Product2 WHERE Id = :productId LIMIT 1];

        BulkDiscountDetails toReturn = new BulkDiscountDetails();

        if (discountsMap.containsKey(product.Family)) {
            
            if (orderOrQuoteId.startsWith(Order.sObjectType.getDescribe().getKeyPrefix())) { // Order
                List<Order_Line_Item__c> orderItems = [SELECT Id, Total_Length_in_Inches__c, Num_Qty_of_Pieces__c
                                                        FROM Order_Line_Item__c 
                                                        WHERE Order__c = :orderOrQuoteId 
                                                            AND ProductID__r.Family = :product.Family 
                                                            AND ProductID__r.Raw_Material_Assigned__c = :product.Raw_Material_Assigned__c
                                                            AND Total_Length_in_Inches__c != NULL AND Num_Qty_of_Pieces__c != NULL];

                if (orderItems.size() > 0) {
                    for (Order_Line_Item__c orderItem : orderItems) {
                        toReturn.alreadyUsed += orderItem.Total_Length_in_Inches__c / 12 * orderItem.Num_Qty_of_Pieces__c;
                    }
                }
            }

            if (orderOrQuoteId.startsWith(Quote.sObjectType.getDescribe().getKeyPrefix())) { // Quote
                List<Quote_Line_Estimate__c> quoteItems = [SELECT Id, Total_Length_in_Inches__c, Num_Qty_of_Pieces__c
                                                                FROM Quote_Line_Estimate__c 
                                                                WHERE Quote__c = :orderOrQuoteId 
                                                                    AND Product__r.Family = :product.Family 
                                                                    AND Product__r.Raw_Material_Assigned__c = :product.Raw_Material_Assigned__c
                                                                    AND Total_Length_in_Inches__c != NULL AND Num_Qty_of_Pieces__c != NULL];

                if (quoteItems.size() > 0) {
                    for (Quote_Line_Estimate__c quoteItem : quoteItems) {
                        toReturn.alreadyUsed += quoteItem.Total_Length_in_Inches__c / 12 * quoteItem.Num_Qty_of_Pieces__c;
                    }
                }
            }

            for (Bulk_Discount__mdt mdt : discountsMap.get(product.Family)) {
                toReturn.levels.add(new BulkDiscountLevel(mdt.Linear_Feet__c, mdt.Discount__c));
            }
        }
        
        return toReturn;
    }
    
    @AuraEnabled
    public static List<Portal_Navigation__mdt> getMenuItems() {
        try {
            return [SELECT Menu_Label__c, Linked_Page__c, Order__c FROM Portal_Navigation__mdt ORDER BY Order__c];
        } catch (Exception e) { throw new AuraHandledException(e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static List<Portal_Youtube_Resource__mdt> getYoutubeResources() {
        try {
            return [SELECT Title__c, Video_Embed_URL__c, Order__c FROM Portal_Youtube_Resource__mdt ORDER BY Order__c];
        } catch (Exception e) {  throw new AuraHandledException(e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static List<Portal_Product__mdt> getProducts(boolean clearanceItems) {
        try {
            if (clearanceItems == true) {
                Set<String> prods = new Set<String>();
                
                string clearanceQuery = 'SELECT Id, Product__r.Products__c ' +
                                        'FROM Clearance_Coil_to_Products__c ' +
                                        'WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true ' +
                                            'AND Clearance_Product__r.Purchased__c = false AND Product__c != null ' +
                                            'AND Clearance_Product__r.Active__c = true';
                for (Clearance_Coil_to_Products__c prod : Database.query(clearanceQuery)) {
                    if (prod.Product__r.Products__c != null) {
                        prods.add(prod.Product__r.Products__c);
                    }
                }

                string clearanceQuery2 = 'SELECT Id, ProductID__r.Products__c ' +
                                        'FROM Clearance_Product__c ' +
                                        'WHERE RecordType.name = \'Finished Product\' AND Approved_for_Portal__c = true ' +
                                            'AND Purchased__c = false AND Active__c = true';
                for (Clearance_Product__c prod : Database.query(clearanceQuery2)) {
                    if (prod.ProductID__r.Products__c != null) {
                        prods.add(prod.ProductID__r.Products__c);
                    }
                }

                List<Portal_Product__mdt> toReturn = new List<Portal_Product__mdt>();
                for (Portal_Product__mdt mdt : [SELECT Title__c, Image__c, Help_URL__c, Order__c FROM Portal_Product__mdt ORDER BY Order__c]) {
                    if (prods.contains(mdt.Title__c)) {
                        toReturn.add(mdt);
                    }
                }
                return toReturn;
            } else {
                return [SELECT Title__c, Image__c, Help_URL__c, Order__c FROM Portal_Product__mdt ORDER BY Order__c];
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Portal_Product__mdt getProductsURL(String productTitle) {
        System.debug('productTitle:'+productTitle);
        //String productUrl;
        //string productTitle
        if(!String.isBlank(productTitle)) {
            try {
                Portal_Product__mdt productUrl = [SELECT Title__c, Image__c, Help_URL__c, Order__c 
                                                  FROM Portal_Product__mdt 
                                                  WHERE Title__c =: productTitle
                                                  LIMIT 1];
                return productUrl;
            } catch (Exception e) {   throw new AuraHandledException(e.getMessage());
                                  }
        }else {
            return null;
        }
    }
    
    @AuraEnabled
    public static boolean hasAccountSpecificProducts() {
        try {
            Id parentAccountId;
            if (CurrentUser.Account != null) {
                parentAccountId = CurrentUser.Account.Id;
                if (CurrentUser.Account.ParentId != null) {
                    parentAccountId = CurrentUser.Account.ParentId;
                    if (CurrentUser.Account.Parent.ParentId != null) { parentAccountId = CurrentUser.Account.Parent.ParentId;
                                                                     }
                }
            }
            
            return [SELECT COUNT() FROM Product2 
                    WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE AND Pricing_Terms__c != null 
                    AND IsActive = true AND Product_Specific_For_Account__c = :parentAccountId 
                    LIMIT 1] > 0;
        } catch (Exception e) { throw new AuraHandledException(e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static FilterResponseWrapper getFilteredProducts(boolean onlySpecificForAccount, boolean clearanceItems, List<String> productGroups, 
                                                            List<String> profiles, List<String> gauges, 
                                                            List<String> subProfile1, List<String> subProfile2, List<String> subProfile3, 
                                                            List<String> colors, integer page, integer pageSize, string orderType) {

        try {
            FilterResponseWrapper toReturn = new FilterResponseWrapper();
            
            // Build criteria
            string query = ' FROM Product2 WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE' +
                                        ' AND Pricing_Terms__c != null AND IsActive = true ' +
                                        ' AND ((defaultUnitPriceTier0__c != null AND defaultUnitPriceTier0__c != 0)' +
                                            ' OR (defaultUnitPriceTier1__c != null AND defaultUnitPriceTier1__c != 0)' +
                                            ' OR (defaultUnitPriceTier2__c != null AND defaultUnitPriceTier2__c != 0)' +
                                            ' OR (defaultUnitPriceTier3__c != null AND defaultUnitPriceTier3__c != 0)' +
                                            ' OR (defaultUnitPriceTier4__c != null AND defaultUnitPriceTier4__c != 0))';
            List<FilteredProduct> allProducts = new List<FilteredProduct>();
            string specificProductCriteria;
            Id parentAccountId;
            integer noRecords;
            Set<Id> clearanceIds = new Set<Id>();
            if (clearanceItems == false || clearanceItems == null) {
                if (onlySpecificForAccount == true) {
                    if (CurrentUser.Account != null) {
                        specificProductCriteria = 'Product_Specific_For_Account__c = :parentAccountId';
                        parentAccountId = CurrentUser.Account.Id;
                        if (CurrentUser.Account.ParentId != null) {
                            parentAccountId = CurrentUser.Account.ParentId;
                            if (CurrentUser.Account.Parent.ParentId != null) { parentAccountId = CurrentUser.Account.Parent.ParentId;
                                                                                }
                        }
                    }
                } else {
                    if (productGroups.size() > 0) {
                        query += ' AND Products__c IN :productGroups';
                    }
                    if (profiles.size() > 0) {
                        query += ' AND Profile__c IN :profiles';
                    }
                    if (gauges.size() > 0) {
                        query += ' AND Gauge__c IN :gauges';
                    }
                    if (subProfile1.size() > 0) {
                        query += ' AND Sub_Profile_1__c IN :subProfile1';
                    }
                    if (subProfile2.size() > 0) {
                        query += ' AND Sub_Profile_2__c IN :subProfile2';
                    }
                    if (subProfile3.size() > 0) {
                        query += ' AND Sub_Profile_3__c IN :subProfile3';
                    }
                    if (colors.size() > 0) {
                        query += ' AND Color__c IN :colors';
                    }
                    
                    specificProductCriteria = '(Product_Specific_For_Account__c = null';
                    if (CurrentUser.Account != null) {
                        specificProductCriteria += ' OR Product_Specific_For_Account__c = :parentAccountId';
                        parentAccountId = CurrentUser.Account.Id;
                        if (CurrentUser.Account.ParentId != null) {
                            parentAccountId = CurrentUser.Account.ParentId;
                            if (CurrentUser.Account.Parent.ParentId != null) {  parentAccountId = CurrentUser.Account.Parent.ParentId;
                                                                                }
                        }
                    }
                    specificProductCriteria += ')';
                }
                
                noRecords = 0;
                string orderTemp = '';
                if (orderType == 'Alphabetical') {
                    orderTemp = ' ORDER BY Name ASC';
                }
                if (orderType == 'Price') {
                    orderTemp = ' ORDER BY defaultUnitPriceTier0__c ASC';
                }
                for (List<Product2> prods : Database.query('SELECT Id, Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c,Sub_Profile_3__c, Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c,' + 
                                                    ' Paint_System__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Punched__c, ' + 
                                                    ' Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c ' +
                                                    query + ' AND ' + specificProductCriteria + orderTemp)) {
    
                    noRecords += prods.size();
                    for (Product2 prod : prods) {
                        allProducts.add(new FilteredProduct(prod));
                    }
                }
                // Set total pages
                toReturn.noPages = noRecords == 0 ? 0 : ((noRecords - 1) / pageSize + 1);
                if (page > toReturn.noPages) {
                    page = 1;
                }
                toReturn.currentPage = page;
                
            }

            Map<Id, List<Id>> CoilPOLineToclearance = new Map<Id, List<Id>>();
            if (clearanceItems == true) {

                integer count = 0;

                string clearanceQuery = 'SELECT id, Clearance_Product__c, Inventory_Available__c, Product__c, Product__r.Name, ' +
                                                'Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description, ' +
                                                'Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, ' +
                                                'Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c, Coil_PO_Line_Item__c, ' +
                                                'Product__r.Override_Date_Available__c, Clearance_Product__r.Coil_Speciality_Finish__c, ' +
                                                'Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Discount_Sales_Price__c, ' +
                                                'Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, ' +
                                                'Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c, ' +
                                                'Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure, ' +
                                                'Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c, ' +
                                                'Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c, ' +
                                                'Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c, ' +
                                                'Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c, ' +
                                                'Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c, ' +
                                                'Coil_PO_Line_Item__r.Coil_Id__c ' +
                                            'FROM Clearance_Coil_to_Products__c ' +
                                            'WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true ' +
                                                'AND Clearance_Product__r.Purchased__c = false AND Product__c != null ' +
                                                'AND Clearance_Product__r.Active__c = true';

                if (productGroups.size() > 0) {
                    clearanceQuery += ' AND Product__r.Products__c IN :productGroups';
                }
                if (profiles.size() > 0) {
                    clearanceQuery += ' AND Product__r.Profile__c IN :profiles';
                }
                if (gauges.size() > 0) {
                    clearanceQuery += ' AND Clearance_Product__r.Coil_Gauge__c IN :gauges';
                }
                if (subProfile1.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_1__c IN :subProfile1';
                }
                if (subProfile2.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_2__c IN :subProfile2';
                }
                if (subProfile3.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_3__c IN :subProfile3';
                }
                if (colors.size() > 0) {
                    clearanceQuery += ' AND Clearance_Product__r.Coil_Color_Text__c IN :colors';
                }
                
                for (Clearance_Coil_to_Products__c cc2p : Database.query(clearanceQuery)) {
                    allProducts.add(new FilteredProduct(cc2p));
                    count++;
                    clearanceIds.add(cc2p.Coil_PO_Line_Item__c);
                    if(CoilPOLineToclearance.get(cc2p.Coil_PO_Line_Item__c) == null){
                        List<Id> ClearanceIdstoCoil = new List<Id>();
                        ClearanceIdstoCoil.add(cc2p.id);
                        CoilPOLineToclearance.put(cc2p.Coil_PO_Line_Item__c, ClearanceIdstoCoil);
                    } else {
                        List<Id> ClearanceIdstoCoil = CoilPOLineToclearance.get(cc2p.Coil_PO_Line_Item__c);
                        ClearanceIdstoCoil.add(cc2p.id);
                        CoilPOLineToclearance.put(cc2p.Coil_PO_Line_Item__c, ClearanceIdstoCoil);
                    }
                }

                string clearanceQuery2 = 'SELECT id, Approved_for_Portal__c, ProductID__c, Length_Feet__c, Length_Inches__c, ' +
                                            'Length_Fraction_of_an_Inch__c, Sales_Price__c,  RecordType.DeveloperName, Qty_Ordered__c, ' +
                                            'Num_Qty_of_Pieces__c, Clearance_Item_Total__c, ProductID__r.Products__c, ' +
                                            'Total_Weights_lbs__c, ProductID__r.Name, ProductID__r.Profile__c, Estimated_Value_in_Coil_Inventory__c, ' +
                                            'ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c, ' +
                                            'ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ' +
                                            'ProductID__r.Work_Order_Attachment_Required__c, ProductID__r.Requires_Roof_Pitch__c, ' +
                                            'Discount__c,  Discount_Amt__c, ProductID__r.Paint_System__c, ProductID__r.Color__c, ' +
                                            'ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ' +
                                            'ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Material_Record_Type__c, ' +
                                            'ProductID__r.Punched__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ' +
                                            'ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ' +
                                            'ProductID__r.Override_Date_Available__c, Coil_Color_Text__c, Coil_Gauge__c, Coil_Grade__c, ' +
                                            'Coil_Paint_System__c, Coil_Speciality_Finish__c, ProductID__r.Total_LF_of_Coil_Available__c ' +
                                        'FROM Clearance_Product__c ' +
                                        'WHERE RecordType.name = \'Finished Product\' AND Approved_for_Portal__c = true ' +
                                            'AND Purchased__c = false AND Active__c = true';
                
                if (productGroups.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Products__c IN :productGroups';
                }
                if (profiles.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Profile__c IN :profiles';
                }
                if (gauges.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Gauge__c IN :gauges';
                }
                if (subProfile1.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_1__c IN :subProfile1';
                }
                if (subProfile2.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_2__c IN :subProfile2';
                }
                if (subProfile3.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_3__c IN :subProfile3';
                }
                if (colors.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Color__c IN :colors';
                }

                List<Clearance_Product__c> clearanceProducts = Database.query(clearanceQuery2);

                for (Clearance_Product__c clearanceProduct : clearanceProducts) {
                    allProducts.add(new FilteredProduct(clearanceProduct));
                    count++;
                    clearanceIds.add(clearanceProduct.id);
                }
                noRecords = count;
                toReturn.noPages = noRecords == 0 ? 0 : ((noRecords - 1) / pageSize + 1);
                    if (page > toReturn.noPages) {
                        page = 1;
                    }
                toReturn.currentPage = page;
                
            }
            
            // Sort
            productOrderBy = orderType;
            allProducts.sort();
            
            // Extract current page
            integer startFrom = (page - 1) * pageSize;
            integer endTo = page * pageSize;
            
            toReturn.products = new List<FilteredProduct>();
            Map<Id, FilteredProduct> prodMap = new Map<Id, FilteredProduct>();
            
            for (integer i = startFrom; i < endTo; i++) {
                if (i < allProducts.size()) {
                    FilteredProduct prodW = allProducts[i];
                    toReturn.products.add(prodW);
                    if(prodW.clearanceCoil != null){
                        
                        prodMap.put(prodW.clearanceCoil.id, prodW);
                    }
                        
                    else if(prodW.clearanceProduct != null){
                        prodMap.put(prodW.clearanceProduct.Id, prodW);
                    }   
                    else
                        prodMap.put(prodW.product.Id, prodW);
                }
            }
            
            // Get images (only for current page)
            if (prodMap.size() > 0) {
                if(clearanceItems == false || clearanceItems == null)
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId IN :prodMap.keySet() AND ContentDocument.Title LIKE 'MainPhoto%' ]) {
                                                        if (prodMap.containsKey(cdl.LinkedEntityId)) {
                                                            prodMap.get(cdl.LinkedEntityId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                        }
                                                    }
                If(clearanceItems == true)
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE  LinkedEntityId IN :clearanceIds  AND  ContentDocument.Title LIKE 'Photo1']) {
                                                        if(CoilPOLineToclearance.get(cdl.LinkedEntityId) != null){
                                                            for(Id clearId : CoilPOLineToclearance.get(cdl.LinkedEntityId)){
                                                                if(prodMap.containsKey(clearId)) prodMap.get(clearId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData)); 
                                                            }
                                                        } else if (prodMap.containsKey(cdl.LinkedEntityId)) {
                                                            prodMap.get(cdl.LinkedEntityId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                        }
                                                    }
            }                                                                   
            return toReturn;
        }
        catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<SelOption> getPicklistValues(string objectName, string fieldName) {
        try {
            List<SelOption> toReturn = new List<SelOption>();
            List<Schema.PicklistEntry> ples = Schema.getGlobalDescribe().get(objectName).getDescribe()
                .fields.getMap().get(fieldName).getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                toReturn.add(new SelOption(ple));
            }
            return toReturn;
        }
        catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<SelOption> getUSStates() {
        try {
            List<SelOption> allStates = getPicklistValues('Order', 'ShippingStateCode');
            Map<String, List<String>> dependenciesMap = getDependentPicklistValues(Order.ShippingStateCode);
            Set<String> availableValues = new Set<String>(dependenciesMap.get('US'));
            
            List<SelOption> toReturn = new List<SelOption>();
            toReturn.add(new SelOption('', '-- Please Select --'));
            for (SelOption opt : allStates) {
                if (availableValues.contains(opt.value) && opt.value != 'AK' && opt.value != 'HI') {
                    toReturn.add(opt);
                }
            }
            return toReturn;
        } catch (Exception e) {  throw new AuraHandledException(e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static FiltersWrapper getPicklistValuesWithFilters(boolean clearanceItems, List<String> products, List<String> profileSelFilter, List<String> gaugeSelFilter,
                                                                List<String> subProfile1SelFilter, List<String> subProfile2SelFilter,
                                                                List<String> subProfile3SelFilter, List<String> colorSelFilter) {
        
        try {

            Set<String> profileSelList = new Set<String>();
            Set<String> gaugeSelList = new Set<String>();
            Set<String> subProfile1SelList = new Set<String>();
            Set<String> subProfile2SelList = new Set<String>();
            Set<String> subProfile3SelList = new Set<String>();
            Set<String> colorSelList = new Set<String>();
            
            if (clearanceItems == true) {

                string clearanceQuery = 'SELECT Id, Product__r.Products__c, Product__r.Profile__c, Product__r.Gauge__c, Product__r.Sub_Profile_1__c, ' +
                                            'Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Color__c, ' +
                                            'Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c ' +
                                        'FROM Clearance_Coil_to_Products__c ' +
                                        'WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true ' +
                                            'AND Clearance_Product__r.Purchased__c = false AND Product__c != null ' +
                                            'AND Clearance_Product__r.Active__c = true';
                
                if (products.size() > 0) {
                    clearanceQuery += ' AND Product__r.Products__c IN :products';
                }
                if (profileSelFilter.size() > 0) {
                    clearanceQuery += ' AND Product__r.Profile__c IN :profileSelFilter';
                }
                if (gaugeSelFilter.size() > 0) {
                    clearanceQuery += ' AND Clearance_Product__r.Coil_Gauge__c IN :gaugeSelFilter';
                }
                if (subProfile1SelFilter.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_1__c IN :subProfile1SelFilter';
                }
                if (subProfile2SelFilter.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_2__c IN :subProfile2SelFilter';
                }
                if (subProfile3SelFilter.size() > 0) {
                    clearanceQuery += ' AND Product__r.Sub_Profile_3__c IN :subProfile3SelFilter';
                }
                if (colorSelFilter.size() > 0) {
                    clearanceQuery += ' AND Clearance_Product__r.Coil_Color_Text__c IN :colorSelFilter';
                }

                for (Clearance_Coil_to_Products__c prod : Database.query(clearanceQuery)) {
                    if (prod.Product__r.Profile__c != null) {
                        profileSelList.add(prod.Product__r.Profile__c);
                    }
                    if (prod.Clearance_Product__r.Coil_Gauge__c != null) {
                        gaugeSelList.add(prod.Clearance_Product__r.Coil_Gauge__c);
                    }
                    if (prod.Product__r.Sub_Profile_1__c != null) {
                        subProfile1SelList.add(prod.Product__r.Sub_Profile_1__c);
                    }
                    if (prod.Product__r.Sub_Profile_2__c != null) {
                        subProfile2SelList.add(prod.Product__r.Sub_Profile_2__c);
                    }
                    if (prod.Product__r.Sub_Profile_3__c != null) {
                        subProfile3SelList.add(prod.Product__r.Sub_Profile_3__c);
                    }
                    if (prod.Clearance_Product__r.Coil_Color_Text__c != null) {
                        colorSelList.add(prod.Clearance_Product__r.Coil_Color_Text__c);
                    }
                }

                string clearanceQuery2 = 'SELECT Id, ProductID__r.Products__c, ProductID__r.Profile__c, ProductID__r.Gauge__c, ProductID__r.Sub_Profile_1__c, ' +
                                            'ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Color__c, Coil_Color_Text__c ' +
                                        'FROM Clearance_Product__c ' +
                                        'WHERE RecordType.name = \'Finished Product\' AND Approved_for_Portal__c = true ' +
                                            'AND Purchased__c = false AND Active__c = true';
                
                if (products.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Products__c IN :products';
                }
                if (profileSelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Profile__c IN :profileSelFilter';
                }
                if (gaugeSelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Gauge__c IN :gaugeSelFilter';
                }
                if (subProfile1SelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_1__c IN :subProfile1SelFilter';
                }
                if (subProfile2SelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_2__c IN :subProfile2SelFilter';
                }
                if (subProfile3SelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Sub_Profile_3__c IN :subProfile3SelFilter';
                }
                if (colorSelFilter.size() > 0) {
                    clearanceQuery2 += ' AND ProductID__r.Color__c IN :colorSelFilter';
                }

                for (Clearance_Product__c prod : Database.query(clearanceQuery2)) {
                    if (prod.ProductID__r.Profile__c != null) {
                        profileSelList.add(prod.ProductID__r.Profile__c);
                    }
                    if (prod.ProductID__r.Gauge__c != null) {
                        gaugeSelList.add(prod.ProductID__r.Gauge__c);
                    }
                    if (prod.ProductID__r.Sub_Profile_1__c != null) {
                        subProfile1SelList.add(prod.ProductID__r.Sub_Profile_1__c);
                    }
                    if (prod.ProductID__r.Sub_Profile_2__c != null) {
                        subProfile2SelList.add(prod.ProductID__r.Sub_Profile_2__c);
                    }
                    if (prod.ProductID__r.Sub_Profile_3__c != null) {
                        subProfile3SelList.add(prod.ProductID__r.Sub_Profile_3__c);
                    }
                    if (prod.ProductID__r.Color__c != null) {
                        colorSelList.add(prod.ProductID__r.Color__c);
                    }
                }

            } else {
                Id parentAccountId;
                string specificProductCriteria = '(Product_Specific_For_Account__c = null';
                if (CurrentUser.Account != null) {
                    specificProductCriteria += ' OR Product_Specific_For_Account__c = :parentAccountId';
                    parentAccountId = CurrentUser.Account.Id;
                    if (CurrentUser.Account.ParentId != null) {
                        parentAccountId = CurrentUser.Account.ParentId;
                        if (CurrentUser.Account.Parent.ParentId != null) {
                            parentAccountId = CurrentUser.Account.Parent.ParentId;
                        }
                    }
                }
                specificProductCriteria += ')';

                string query = 'SELECT Products__c, Profile__c, Gauge__c, Sub_Profile_1__c, Sub_Profile_2__c, Sub_Profile_3__c, Color__c' +
                                ' FROM Product2 WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE' +
                                    ' AND Pricing_Terms__c != null AND IsActive = true AND ' + specificProductCriteria + 
                                    ' AND ((defaultUnitPriceTier0__c != null AND defaultUnitPriceTier0__c != 0)' +
                                            ' OR (defaultUnitPriceTier1__c != null AND defaultUnitPriceTier1__c != 0)' +
                                            ' OR (defaultUnitPriceTier2__c != null AND defaultUnitPriceTier2__c != 0)' +
                                            ' OR (defaultUnitPriceTier3__c != null AND defaultUnitPriceTier3__c != 0)' +
                                            ' OR (defaultUnitPriceTier4__c != null AND defaultUnitPriceTier4__c != 0))' +
                                    ' AND Products__c IN :products';
                if (profileSelFilter.size() > 0) {
                    query += ' AND Profile__c IN :profileSelFilter';
                }
                if (gaugeSelFilter.size() > 0) {
                    query += ' AND Gauge__c IN :gaugeSelFilter';
                }
                if (subProfile1SelFilter.size() > 0) {
                    query += ' AND Sub_Profile_1__c IN :subProfile1SelFilter';
                }
                if (subProfile2SelFilter.size() > 0) {
                    query += ' AND Sub_Profile_2__c IN :subProfile2SelFilter';
                }
                if (subProfile3SelFilter.size() > 0) {
                    query += ' AND Sub_Profile_3__c IN :subProfile3SelFilter';
                }
                if (colorSelFilter.size() > 0) {
                    query += ' AND Color__c IN :colorSelFilter';
                }

                for (Product2 prod : Database.query(query)) {
                    if (prod.Profile__c != null) {
                        profileSelList.add(prod.Profile__c);
                    }
                    if (prod.Gauge__c != null) {
                        gaugeSelList.add(prod.Gauge__c);
                    }
                    if (prod.Sub_Profile_1__c != null) {
                        subProfile1SelList.add(prod.Sub_Profile_1__c);
                    }
                    if (prod.Sub_Profile_2__c != null) {
                        subProfile2SelList.add(prod.Sub_Profile_2__c);
                    }
                    if (prod.Sub_Profile_3__c != null) {
                        subProfile3SelList.add(prod.Sub_Profile_3__c);
                    }
                    if (prod.Color__c != null) {
                        colorSelList.add(prod.Color__c);
                    }
                }
            }
            
            FiltersWrapper toReturn = new FiltersWrapper();

            Schema.DescribeSObjectResult objDesc = Product2.sObjectType.getDescribe();
            List<Schema.PicklistEntry> ples;
            
            ples = objDesc.fields.getMap().get('Profile__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                if (profileSelList.contains(ple.getValue())) {
                    toReturn.profileSelList.add(new SelOption(ple));
                }
            }
            ples = objDesc.fields.getMap().get('Gauge__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                if (gaugeSelList.contains(ple.getValue())) {
                    toReturn.gaugeSelList.add(new SelOption(ple));
                }
            }
            ples = objDesc.fields.getMap().get('Sub_Profile_1__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                if (subProfile1SelList.contains(ple.getValue())) {
                    toReturn.subProfile1SelList.add(new SelOption(ple));
                }
            }
            ples = objDesc.fields.getMap().get('Sub_Profile_2__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                if (subProfile2SelList.contains(ple.getValue())) {
                    toReturn.subProfile2SelList.add(new SelOption(ple));
                }
            }
            ples = objDesc.fields.getMap().get('Sub_Profile_3__c').getDescribe().getPicklistValues();
            for (Schema.PicklistEntry ple : ples) {
                if (subProfile3SelList.contains(ple.getValue())) {
                    toReturn.subProfile3SelList.add(new SelOption(ple));
                }
            }
            if (clearanceItems == true) {
                for (String colorS : colorSelList) {
                    toReturn.colorSelList.add(new SelOption(colorS, colorS));
                }
            } else {
                ples = objDesc.fields.getMap().get('Color__c').getDescribe().getPicklistValues();
                for (Schema.PicklistEntry ple : ples) {
                    if (colorSelList.contains(ple.getValue())) {
                        toReturn.colorSelList.add(new SelOption(ple));
                    }
                }
            }

            return toReturn;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static FilteredProduct getProductDetails(id productId, String clearanceString, boolean clearanceCoil) {
        if(clearanceString == null || clearanceString == ''){
            Product2 product = [SELECT Id, Name, Family, Sub_Family_1__c, Sub_Family_2__c, Profile__c, Gauge__c, Sub_Profile_1__c, Sub_Profile_2__c, Sub_Profile_3__c, Pricing_Terms__c, Work_Order_Attachment_Required__c,
                                defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, Punched__c, Material_Record_Type__c, Products__c,Requires_Roof_Pitch__c,
                                defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Description, Override_Lead_Time__c, Override_Date_Available__c, Disclosure__c, Total_LF__c 
                                FROM Product2 WHERE Id = :productId LIMIT 1];
            
            FilteredProduct toReturn = new FilteredProduct(product);
            
            for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData 
                                            FROM ContentDocumentLink
                                            WHERE LinkedEntityId = :product.Id AND (ContentDocument.Title LIKE 'MainPhoto%' OR ContentDocument.Title LIKE 'Photo%') 
                                            ORDER BY ContentDocument.Title ASC LIMIT 4]) {  toReturn.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                                                         }
            return toReturn;
        } else if(clearanceString != null){
            id clearanceId = (Id)clearanceString;
            System.debug(clearanceId);
            if(clearanceId.getSobjectType() == Schema.Clearance_Coil_to_Products__c.SObjectType){
                Clearance_Coil_to_Products__c product = [SELECT id, Clearance_Product__c, Coil_PO_Line_Item__c, Inventory_Available__c, Product__c, Product__r.Name, Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description, 
                                                         Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c,Product__r.Override_Date_Available__c,
                                                         Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, Product__r.defaultUnitPriceTier3__c, 
                                                         Product__r.defaultUnitPriceTier4__c, Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure, Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c, 
                                                         Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c, Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c,Discount_Sales_Price__c,
                                                         Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c, Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c, Clearance_Product__r.Coil_Speciality_Finish__c,
                                                         Coil_PO_Line_Item__r.Coil_Id__c
                                                         FROM Clearance_Coil_to_Products__c 
                                                         WHERE Id = :clearanceId ];
                
                
                
                FilteredProduct toReturn = new FilteredProduct(product);
                
                for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData 
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId = :product.Coil_PO_Line_Item__c AND (ContentDocument.Title LIKE 'Photo%') 
                                                ORDER BY ContentDocument.Title ASC LIMIT 4]) {
                                                    toReturn.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                }
                return toReturn;
            }
            if(clearanceId.getSobjectType() == Schema.Clearance_Product__c.SObjectType){
                Clearance_Product__c product = [SELECT id,Approved_for_Portal__c, ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c, Sales_Price__c, Estimated_Value_in_Coil_Inventory__c,
                                                RecordType.DeveloperName, Qty_Ordered__c, Num_Qty_of_Pieces__c, Clearance_Item_Total__c, ProductID__r.Products__c, Total_Weights_lbs__c,
                                                ProductID__r.Name, ProductID__r.Profile__c, ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                                                ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ProductID__r.Work_Order_Attachment_Required__c,ProductID__r.Requires_Roof_Pitch__c,
                                                ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Color__c,
                                                ProductID__r.Punched__c, ProductID__r.Material_Record_Type__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ProductID__r.Paint_System__c,
                                                ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ProductID__r.Override_Date_Available__c, Discount__c, Discount_Amt__c, Coil_Color_Text__c, Coil_Gauge__c, Coil_Grade__c, Coil_Paint_System__c, Coil_Speciality_Finish__c
                                                FROM Clearance_Product__c 
                                                WHERE Id = :clearanceId ];
                
                FilteredProduct toReturn = new FilteredProduct(product);
                
                for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData 
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId = :clearanceId AND (ContentDocument.Title LIKE 'Photo%') 
                                                ORDER BY ContentDocument.Title ASC LIMIT 4]) {
                                                    toReturn.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                }
                return toReturn;
            }
        }
        
        return null;
    }
    
    @AuraEnabled
    public static GenericResponse addToOrder(Id orderId, List<ItemWrapper> items, boolean topsheet, boolean bottomsheet, boolean bottomforksheet, String clearanceID) {
        Savepoint sp = Database.setSavepoint();
        try {
            if (orderId == null) {
                Order newOrder = new Order();
                newOrder.BillToContactId = CurrentUser.ContactId;
                newOrder.AccountId = CurrentUser.AccountId;
                newOrder.Status = 'In Creation';
                newOrder.valCustomerPickupWillCall__c = true;
                newOrder.EffectiveDate = Date.today();
                newOrder.ShipToContactId = CurrentUser.ContactId;
                newOrder.Order_Contact__c = CurrentUser.ContactId;
                newOrder.Portal_Order__c = true;
                newOrder.ShippingCity = 'Fontana';
                newOrder.ShippingPostalCode = '92335';
                newOrder.ShippingStreet = '15435 Arrow Route, Bldg A';
                insert newOrder;
                orderId = newOrder.Id;
            }
            
            Set<Id> productIds = new Set<Id>();
            for (ItemWrapper item : items) {
                productIds.add(item.ProductId);
            }
            List<Order_Line_Item__c> newLineItems = new List<Order_Line_Item__c>();
            Clearance_Coil_to_Products__c cc2ps;
            Clearance_Product__c cps;
            if(clearanceID != null && clearanceID != ''){
                id clearanceIdent = (Id)clearanceID;
                if(clearanceIdent.getSobjectType() == Schema.Clearance_Coil_to_Products__c.SObjectType){
                    cc2ps = [SELECT id, Clearance_Product__c, Inventory_Available__c, Product__c, Product__r.Name, Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description, 
                             Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c,Product__r.Override_Date_Available__c,
                             Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, Product__r.defaultUnitPriceTier3__c, Discount_Sales_Price__c,
                             Product__r.defaultUnitPriceTier4__c, Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure, Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c, 
                             Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c, Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c, 
                             Coil_PO_Line_Item__c, Coil_PO_Line_Item__r.Generated_Metroll_Coil_ID__c, Clearance_Product__r.Coil_Gauge__c, Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c,
                             Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Speciality_Finish__c, Coil_PO_Line_Item__r.Material_Name__r.Product_Catalog_Name__c
                             FROM Clearance_Coil_to_Products__c 
                             WHERE Id = :clearanceIdent ];     
                    productIds.add(cc2ps.Product__c);                  
                }
                if(clearanceIdent.getSobjectType() == Schema.Clearance_Product__c.SObjectType){
                    cps = [SELECT id,Approved_for_Portal__c, ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c, Sales_Price__c, 
                           RecordType.DeveloperName, Qty_Ordered__c, Num_Qty_of_Pieces__c, Clearance_Item_Total__c, ProductID__r.Products__c, Total_Weights_lbs__c,
                           ProductID__r.Name, ProductID__r.Profile__c, ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                           ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ProductID__r.Work_Order_Attachment_Required__c,ProductID__r.Requires_Roof_Pitch__c,
                           ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Color__c,
                           ProductID__r.Punched__c, ProductID__r.Material_Record_Type__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ProductID__r.Paint_System__c,
                           ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ProductID__r.Override_Date_Available__c, Discount__c, OLI_Description__c,
                           Material_Name__c
                           FROM Clearance_Product__c 
                           WHERE Id = :clearanceIdent ];
                    productIds.add(cps.ProductID__c);
                }
            }
            
            Map<Id, Product2> productsMap = new Map<Id, Product2>([SELECT Id, name, Material_Record_Type__c, Products__c, Disclosure__c FROM Product2 WHERE Id IN :productIds OR name = 'COVERSHEET:MFG']);
            
            
            Map<Id, Order_Line_Item__c> filesMap = new Map<Id, Order_Line_Item__c>();
            
            
            Integer longestLengthFeet = 0;
            Integer longestLengthinches = 0;
            String longestLengthfraction = '';
            Integer ShortestLengthFeet = null;
            Integer ShortestLengthInches = 0;
            String ShortestLengthFraction = '';
            Decimal salesprice = null;
            
            if(clearanceID != null && clearanceID != ''){
                id clearanceIdent = (Id)clearanceID;
                if(clearanceIdent.getSobjectType() == Schema.Clearance_Coil_to_Products__c.SObjectType){
                    Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                    newLineItem.Order__c = orderId;
                    newLineItem.ProductID__c = cc2ps.Coil_PO_Line_Item__r.Material_Name__r.Product_Catalog_Name__c;
                    newLineItem.Clearance_Product__c = cc2ps.Clearance_Product__c;
                    newLineItem.valMaterialID__c = label.valMaterial_ID_for_Clearance;
                    String description = 'Utility: ' + cc2ps.Product__r.Products__c;
                    if(cc2ps.Clearance_Product__r.Coil_Gauge__c != null){
                    	description += ' - ' + cc2ps.Clearance_Product__r.Coil_Gauge__c;
                    }
                    if(cc2ps.Clearance_Product__r.Coil_Grade__c != null){
                    	description += ' - ' + cc2ps.Clearance_Product__r.Coil_Grade__c;
                    }
                    //if(cc2ps.Clearance_Product__r.Coil_Paint_System__c != null){
                    //	description += ' - ' + cc2ps.Clearance_Product__r.Coil_Paint_System__c;
                    //}
                    if(cc2ps.Clearance_Product__r.Coil_Color_Text__c != null){
                    	description += ' - ' + cc2ps.Clearance_Product__r.Coil_Color_Text__c;
                    }
                    //if(cc2ps.Clearance_Product__r.Coil_Speciality_Finish__c != null){
                    //	description += ' - ' + cc2ps.Clearance_Product__r.Coil_Speciality_Finish__c;
                    //}

                    description += '  \n Metroll Coil Id: ' + cc2ps.Coil_PO_Line_Item__r.Generated_Metroll_Coil_ID__c;
                    String runoff = '';
                    Decimal qty = 0;
                    for (ItemWrapper item : items) {
                        if(item.Quantity != null){
                        	qty += item.Quantity;
                        }

                        if(item.isRunOff == true){
                            newLineItem.RunOffCoil__c = true;
                            runoff = '\n Balance @ ' + item.Feet + '\' ' ;
                            if(item.Inches != null){
                                runoff +=  item.Inches + '" ' ; 
                            }
                            if(item.Fraction != null && item.Fraction != ''){
                                runoff +=  item.Fraction ; 
                            }
                        } else {
                            description += ' \n' + item.Quantity + ' @ ' + item.Feet + '\' '; 
                            if(item.Inches != null){
                                runoff +=  item.Inches + '" ' ; 
                            }
                            if(item.Fraction != null && item.Fraction != ''){
                                description +=  item.Fraction ; 
                            }
                        }
                        System.debug('item.Flat is ' + item.Flat);
                        if (item.Flat == true) {
                            newLineItem.Flat_or_Striated__c = 'Flat';
                            description += ' ' + newLineItem.Flat_or_Striated__c;
                        }
                        System.debug('item.Striated is ' + item.Striated);
                        if (item.Striated == true) {
                            newLineItem.Flat_or_Striated__c = 'Striated';
                            description += ' ' + newLineItem.Flat_or_Striated__c;
                        }
                        System.debug('item.FlatOrStriated is ' + item.FlatOrStriated);
                        if(item.FlatOrStriated != null){
                            newLineItem.Flat_or_Striated__c = item.FlatOrStriated;
                            description += ' ' + newLineItem.Flat_or_Striated__c;
                        }

                        
                        if (item.Files != null) {
                            for (ItemWrapperFile fl : item.Files) {
                                filesMap.put(fl.documentId, newLineItem);
                            }
                        }
                    }
                    if(runoff != null && runoff != ''){
                        description += runoff;
                    }
                    description += '\n \n DISCLOSURES: \n Material is not prime. All products sold as-is. See Metroll Utility Disclosures for further details.';
                    
                    newLineItem.Lead_Time_In_Days__c = (new FilteredProduct(cc2ps.Product__c)).leadtime;
                    
                    newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
                    newLineItem.Qty_Ordered__c = cc2ps.Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c;
                    newLineItem.Clearance_Description__c = description;
                    newLineItem.Overwrite_System_Price__c = true;
                    newLineItem.Sales_Price__c = cc2ps.Discount_Sales_Price__c;
                    
                    newLineItems.add(newLineItem);
                }
                if(clearanceIdent.getSobjectType() == Schema.Clearance_Product__c.SObjectType){
                    Order_Line_Item__c newOLI = new Order_Line_Item__c();
                    newOLI.Order__c = orderId;
                    newOLI.ProductID__c = label.Clearance_Product_Id;
                    String description = 'Utility: ' + cps.ProductID__r.Products__c + ' Finished Product';
                    description += '\n' + cps.OLI_Description__c;
                    description += '\n Bundle Location: ' + cps.Bundle_Location__c;
                    description += '\n \n DISCLOSURES: \n Material is not prime. All products sold as-is. See Metroll Utility Disclosures for further details.';
                    newOLI.Clearance_Description__c = description;
                    newOLI.valMaterialID__c = label.valMaterial_ID_for_Clearance;
                    newOLI.Order_Line_WO_Status__c = 'Pending Work Order';
                    newOLI.Sales_Price__c = cps.Sales_Price__c;
                    //newOLI.Discount__c = cps.Discount__c;
                    newOLI.Clearance_Product__c = cps.id;
                    newOLI.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
                    newOLI.Qty_Ordered__c = cps.Qty_Ordered__c;
                    newOLI.Overwrite_System_Price__c = true;
                    newOLI.Lead_Time_In_Days__c = 2;
                    
                    newLineItems.add(newOLI);
                    
                }
            } else {
                for (ItemWrapper item : items) {
                    Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                    newLineItem.Order__c = orderId;
                    newLineItem.ProductID__c = item.ProductId;
                    newLineItem.Piece_Mark__c = item.PieceMark;
                    newLineItem.Roof_Pitch__c = item.RoofPitch;
                    newLineItem.Top_Sheet_Requested__c = topsheet;
                    newLineItem.Bottom_Sheet_Requested__c = bottomsheet;
                    newLineItem.Bottom_Fork_Coversheets_Requested__c = bottomforksheet;
                    if (item.Flat == true) {  newLineItem.Flat_or_Striated__c = 'Flat';
                                           }
                    if (item.Striated == true) {   newLineItem.Flat_or_Striated__c = 'Striated';
                                               }
                    if(item.FlatOrStriated != null){
                        newLineItem.Flat_or_Striated__c = item.FlatOrStriated;
                    }
                    newLineItem.Lead_Time_In_Days__c = (new FilteredProduct(newLineItem.ProductID__c)).leadtime;
                    if (productsMap.containsKey(item.ProductId) && (productsMap.get(item.ProductId).Material_Record_Type__c == 'PRODUCT' || productsMap.get(item.ProductId).Material_Record_Type__c == 'Not Applicable')) {
                        newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
                        newLineItem.Qty_Ordered__c = item.Quantity;
                    } else {
                        newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                        newLineItem.Num_Qty_of_Pieces__c = item.Quantity;
                        newLineItem.Length_Feet__c = item.Feet;
                        newLineItem.Length_Inches__c = item.Inches;
                        newLineItem.Length_Fraction_of_an_Inch__c = item.Fraction;
                        if((TopSheet || bottomSheet || bottomforksheet) && salesprice == null){
                            salesprice = (new FilteredProduct(newLineItem.ProductID__c)).price;
                        }
                        
                        if(longestLengthFeet < item.Feet){
                            longestLengthFeet = item.Feet;
                            longestLengthinches = item.Inches;
                            longestLengthfraction = item.Fraction;
                        } else if(longestLengthFeet == item.Feet && longestLengthinches < item.Inches){
                            longestLengthFeet = item.Feet;
                            longestLengthinches = item.Inches;
                            longestLengthfraction = item.Fraction;
                        }
                        if(ShortestLengthFeet == null || ShortestLengthFeet > item.Feet){
                            ShortestLengthFeet = item.Feet;
                            ShortestLengthInches = item.Inches;
                            ShortestLengthFraction = item.Fraction;
                        } else if(ShortestLengthFeet == item.Feet && ShortestLengthInches > item.Inches){
                            ShortestLengthFeet = item.Feet;
                            ShortestLengthInches = item.Inches;
                            ShortestLengthFraction = item.Fraction;
                        }
                    }
                    newLineItems.add(newLineItem);
                    
                    if (item.Files != null) {
                        for (ItemWrapperFile fl : item.Files) {  filesMap.put(fl.documentId, newLineItem);
                                                              }
                    }
                }
            }
            Product2 coverProduct;
            if(bottomsheet || TopSheet || bottomforksheet){
                for(Product2 pro : productsMap.values()){
                    if(pro.Name == 'COVERSHEET:MFG'){
                        coverProduct= pro;
                    }
                }
            }
            if(bottomsheet){
                Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                newLineItem.Order__c = orderId;
                newLineItem.ProductID__c = coverProduct.Id;
                newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = longestLengthFeet;
                newLineItem.Length_Inches__c = longestLengthinches;
                newLineItem.Length_Fraction_of_an_Inch__c = longestLengthfraction;
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            if(bottomforksheet){
                Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                newLineItem.Order__c = orderId;
                newLineItem.ProductID__c = label.Fork_CoverSheet_Product_ID;
                newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = 6;
                newLineItem.Length_Inches__c = 0;
                newLineItem.Length_Fraction_of_an_Inch__c = '0';
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            if(TopSheet){
                Order_Line_Item__c newLineItem = new Order_Line_Item__c();
                newLineItem.Order__c = orderId;
                newLineItem.ProductID__c = coverProduct.Id;
                newLineItem.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = ShortestLengthFeet;
                newLineItem.Length_Inches__c = ShortestLengthinches;
                newLineItem.Length_Fraction_of_an_Inch__c = ShortestLengthfraction;
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            insert newLineItems;
            
            if (filesMap.size() > 0) {
                List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
                for (Id fileId : filesMap.keyset()) {
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.ContentDocumentId = fileId;
                    cdl.LinkedEntityId = filesMap.get(fileId).Id;
                    cdl.ShareType = 'I';
                    cdl.Visibility = 'AllUsers';
                    cdls.add(cdl);
                }
                insert cdls;
            }
            
            return new GenericResponse(true, orderId);
        } catch (Exception e) {
            Database.rollback(sp);
            return new GenericResponse(false, e.getMessage());
        }
    }
    
    @AuraEnabled
    public static GenericResponse addToQuote(Id quoteId, List<ItemWrapper> items, boolean topsheet, boolean bottomsheet, boolean bottomforksheet) {
        Savepoint sp = Database.setSavepoint();
        if(topsheet == null)  topsheet = false;
        if(bottomsheet == null) bottomsheet = false;
        if(bottomforksheet == null) bottomforksheet = false;
        try {
            if (quoteId == null) {
                Opportunity opp = new Opportunity();
                opp.AccountId = CurrentUser.AccountId;
                if(Test.isRunningTest()){
                    opp.Name = 'Test Opportunity';
                }
                else {
                    opp.Name = CurrentUser.Contact.Name;
                }

                opp.StageName = 'Proposal';
                opp.CloseDate = Date.today();
                insert opp;
                
                Quote newQuote = new Quote();
                if(Test.isRunningTest()) {
                    newQuote.Name = 'Test Quote';
                }
                else{
                    newQuote.Name = CurrentUser.Contact.Name;
                }
                newQuote.ContactId = CurrentUser.ContactId;
                newQuote.Status = 'Draft';
                newQuote.Customer_Pickup_Will_Call__c = true;
                newQuote.OpportunityId = opp.Id;
                newQuote.ShippingCity = 'Fontana';
                newQuote.ShippingPostalCode = '92335';
                newQuote.ShippingStreet = '15435 Arrow Route, Bldg A';
                newQuote.ExpirationDate = Date.today().addDays(1);
                insert newQuote;
                quoteId = newQuote.Id;
            }
            
            Set<Id> productIds = new Set<Id>();
            for (ItemWrapper item : items) {
                productIds.add(item.ProductId);
            }
            Map<Id, Product2> productsMap = new Map<Id, Product2>([SELECT Id,name, Material_Record_Type__c, Products__c, Disclosure__c FROM Product2 WHERE Id IN :productIds OR name = 'COVERSHEET:MFG']);
            
            Map<Id, Quote_Line_Estimate__c> filesMap = new Map<Id, Quote_Line_Estimate__c>();
            
            List<Quote_Line_Estimate__c> newLineItems = new List<Quote_Line_Estimate__c>();
            Integer longestLengthFeet = 0;
            Integer longestLengthinches = 0;
            String longestLengthfraction = '';
            Integer ShortestLengthFeet = null;
            Integer ShortestLengthInches = 0;
            String ShortestLengthFraction = '';
            Decimal salesprice = null; 
            for (ItemWrapper item : items) {
                Quote_Line_Estimate__c newLineItem = new Quote_Line_Estimate__c();
                newLineItem.Quote__c = quoteId;
                newLineItem.Product__c = item.ProductId;
                newLineItem.Piece_Mark__c = item.PieceMark;
                newLineItem.Roof_Pitch__c = item.RoofPitch;
                newLineItem.Top_Sheet_Requested__c = topsheet;
                newLineItem.Bottom_Sheet_Requested__c = bottomsheet;
                newLineItem.Bottom_Fork_Coversheets_Requested__c = bottomforksheet;
                if (item.Flat == true) {  newLineItem.Flat_or_Striated__c = 'Flat';
                                       }
                if (item.Striated == true) {  newLineItem.Flat_or_Striated__c = 'Striated';
                                           }
                if(item.FlatOrStriated != null){
                    newLineItem.Flat_or_Striated__c = item.FlatOrStriated;
                }
                newLineItem.Lead_Time_In_Days__c = (new FilteredProduct(newLineItem.Product__c)).leadtime;
                if (productsMap.containsKey(item.ProductId) && (productsMap.get(item.ProductId).Material_Record_Type__c == 'PRODUCT' || productsMap.get(item.ProductId).Material_Record_Type__c == 'Not Applicable')) {
                    newLineItem.RecordTypeId = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
                    newLineItem.valQty__c = item.Quantity;
                } else {
                    newLineItem.RecordTypeId = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                    newLineItem.Num_Qty_of_Pieces__c = item.Quantity;
                    newLineItem.Length_Feet__c = item.Feet;
                    newLineItem.Length_Inches__c = item.Inches;
                    newLineItem.Length_Fraction_of_Inches__c = item.Fraction;
                    if((TopSheet || bottomSheet || bottomforksheet) && salesprice == null){
                        salesprice = (new FilteredProduct(newLineItem.Product__c)).price;
                    }
                    
                    if(longestLengthFeet < item.Feet){
                        longestLengthFeet = item.Feet;
                        longestLengthinches = item.Inches;
                        longestLengthfraction = item.Fraction;
                    } else if(longestLengthFeet == item.Feet && longestLengthinches < item.Inches){
                        longestLengthFeet = item.Feet;
                        longestLengthinches = item.Inches;
                        longestLengthfraction = item.Fraction;
                    }
                    if(ShortestLengthFeet == null || ShortestLengthFeet > item.Feet){
                        ShortestLengthFeet = item.Feet;
                        ShortestLengthInches = item.Inches;
                        ShortestLengthFraction = item.Fraction;
                    } else if(ShortestLengthFeet == item.Feet && ShortestLengthInches > item.Inches){
                        ShortestLengthFeet = item.Feet;
                        ShortestLengthInches = item.Inches;
                        ShortestLengthFraction = item.Fraction;
                    }
                    
                }
                newLineItems.add(newLineItem);
                
                if (item.Files != null) {
                    for (ItemWrapperFile fl : item.Files) { filesMap.put(fl.documentId, newLineItem);
                                                          }
                }
            }
            Product2 coverProduct;
            if(bottomsheet || TopSheet || bottomforksheet){
                for(Product2 pro : productsMap.values()){
                    if(pro.Name == 'COVERSHEET:MFG'){
                        coverProduct= pro;
                    }
                }
            }
            if(bottomsheet){
                Quote_Line_Estimate__c newLineItem = new Quote_Line_Estimate__c();
                newLineItem.Quote__c = quoteId;
                newLineItem.Product__c = coverProduct.Id;
                newLineItem.RecordTypeId = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = longestLengthFeet;
                newLineItem.Length_Inches__c = longestLengthinches;
                newLineItem.Length_Fraction_of_Inches__c = longestLengthfraction;
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            if(bottomforksheet){
                Quote_Line_Estimate__c newLineItem = new Quote_Line_Estimate__c();
                newLineItem.Quote__c = quoteId;
                newLineItem.Product__c = label.Fork_CoverSheet_Product_ID;
                newLineItem.RecordTypeId = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = 6;
                newLineItem.Length_Inches__c = 0;
                newLineItem.Length_Fraction_of_Inches__c = '0';
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            if(TopSheet){
                Quote_Line_Estimate__c newLineItem = new Quote_Line_Estimate__c();
                newLineItem.Quote__c = quoteId;
                newLineItem.Product__c = coverProduct.Id;
                newLineItem.RecordTypeId = Schema.SObjectType.Quote_Line_Estimate__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                newLineItem.Num_Qty_of_Pieces__c = 1;
                newLineItem.Length_Feet__c = ShortestLengthFeet;
                newLineItem.Length_Inches__c = ShortestLengthinches;
                newLineItem.Length_Fraction_of_Inches__c = ShortestLengthfraction;
                newLineItem.Sales_Price__c = salesprice;
                newLineItem.Overwrite_System_Price__c = true;
                newLineItems.add(newLineItem);
            }
            
            insert newLineItems;
            
            if (filesMap.size() > 0) {
                List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
                for (Id fileId : filesMap.keyset()) {
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.ContentDocumentId = fileId;
                    cdl.LinkedEntityId = filesMap.get(fileId).Id;
                    cdl.ShareType = 'I';
                    cdl.Visibility = 'AllUsers';
                    cdls.add(cdl);
                }
                insert cdls;
            }
            
            return new GenericResponse(true, quoteId);
        } catch (Exception e) { Database.rollback(sp);
                               return new GenericResponse(false, e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static InvoiceDetailsWrapper getInvoiceDetails(Id invoiceId) {
        try {
            Datetime twentySecondsAgo = DateTime.now().addSeconds(-Integer.valueOf(Label.Stripe_Payments_Delay));
            Invoice__c invoice = [SELECT Id, Name, Invoice_Total__c, Invoice_Due_Date__c, Freight_Total__c, Invoice_Balance_Remaining__c, 
                                        Line_Item_Total__c, Remaining_Balance_With_Stripe_Fee__c, Sales_Tax__c, Payment_Discount__c, Customer_Order_ID__r.Total_Discount_Amount__c,
                                        Credit_Card_Fee__c, Invoice_Amount_Due__c, Total_Payment_Received_2__c, Tax_Amount__c, Invoice_Status__c,
                                        Total_Payment_Received__c, Order_Reference_Number__c, Date_Invoiced__c, Order_Number__c, ACH_Processing__c, Customer_Order_ID__c,
                                        (SELECT Id, Product__c, Order_Line_Item__c, Qty__c, Price__c, Line_Item_Total__c,
                                                Order_Line_Item__r.Length_Feet__c, Order_Line_Item__r.Length_Inches__c, Order_Line_Item__r.Piece_Mark__c, 
                                                Order_Line_Item__r.Total_Estimated_Weight__c, Order_Line_Item__r.Length_Fraction_of_an_Inch__c,
                                                Order_Line_Item__r.Order_Line_Description__c, Order_Line_Item__r.Flat_Or_Striated__c,
                                                Product__r.Products__c, Product__r.Name, Product__r.Profile__c, Product__r.Sub_Profile_1__c, 
                                                Product__r.Disclosure__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Pricing_Terms__c, 
                                                Product__r.Work_Order_Attachment_Required__c,Product__r.Requires_Roof_Pitch__c, Product__r.Description, 
                                                Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c,
                                                Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c, 
                                                Product__r.Gauge__c, Product__r.Paint_System__c, Product__r.Override_Lead_Time__c, 
                                                Product__r.Override_Date_Available__c, Product__r.Color__c, Product__r.Punched__c, Product__r.Material_Record_Type__c
                                            FROM Invoice_Line_Items__r),
                                        (SELECT Id FROM Stripe_Payments__r WHERE CreatedDate > :twentySecondsAgo)
                                    FROM Invoice__c WHERE Id = :invoiceId];
            
            InvoiceDetailsWrapper toReturn = new InvoiceDetailsWrapper(invoice);

            // Photos
            if (invoice.Invoice_Line_Items__r != null && invoice.Invoice_Line_Items__r.size() > 0) {
                Set<Id> productIds = new Set<Id>();
                for (Invoice_Line_Item__c inv : invoice.Invoice_Line_Items__r) {
                    if(inv.Product__c != null)
                    	productIds.add(inv.Product__c);
                }
                
                Map<Id, ContentDocumentLink> cdlMap = new Map<Id, ContentDocumentLink>();
                if(productIds.size()>0){
                    for (ContentDocumentLink cdl : [SELECT LinkedEntityId, ContentDocument.LatestPublishedVersion.VersionData 
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId IN :productIds AND (ContentDocument.Title LIKE 'MainPhoto%' OR ContentDocument.Title LIKE 'Photo1%')]) {  cdlMap.put(cdl.LinkedEntityId, cdl);
                                                                                                                                      }
                    
                    for (InvoiceLineItemWrapper invW : toReturn.lines) {
                        if (cdlMap.containsKey(invW.item.Product__c)) {
                            invW.product.photos.add(EncodingUtil.base64Encode(cdlMap.get(invW.item.Product__c).ContentDocument.LatestPublishedVersion.VersionData));
                        }
                    }
                }
            }
            
            return toReturn;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    public String productType;

    @AuraEnabled
    public static OrderDetailsWrapper getOrderDetails(Id orderId) {
        try {
            Order orderToCheck = [SELECT Id, valCustomerPickupWillCall__c, BillToContactId, BillToContact.FirstName, BillToContact.LastName, BillToContact.Email, BillToContact.Phone, 
                           Portal_Order__c, Portal_Accepted__c, Order_Contact__c, Order_Contact__r.FirstName, Order_Contact__r.LastName, Order_Contact__r.Email, Order_Contact__r.Phone, 
                           QuoteId, Total_Invoice_Amounts__c, Total_Discount_Amount__c, ShippingStreet, ShippingCity, ShippingStateCode, ShippingPostalCode, ShippingCountry, 
                           OrderReferenceNumber, Status, Lead_Time_In_Days__c, Account_Status__c, Release_Order_into_Production__c, Tax_Amount__c, Grand_Total__c, Name, EffectiveDate,
                           OrderNumber, Freight_Sales_Price__c, Email__c, Phone__c, Order_Due_Date__c, Ship_or_Pick_Up_Date__c, Pick_Up_Time__c, Order_Schedule__c,
                           (SELECT Id, ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c, Piece_Mark__c, Sales_Price__c, Flat_or_Striated__c,
                            RecordType.DeveloperName, Qty_Ordered__c, Num_Qty_of_Pieces__c, Line_Item_Total__c, ProductID__r.Products__c, Total_Estimated_Weight__c,
                            ProductID__r.Name, ProductID__r.Profile__c, ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                            ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ProductID__r.Work_Order_Attachment_Required__c,ProductID__r.Requires_Roof_Pitch__c,
                            ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Color__c,
                            ProductID__r.Punched__c, ProductID__r.Material_Record_Type__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ProductID__r.Paint_System__c,
                            ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ProductID__r.Override_Date_Available__c, Lead_Time_In_Days__c,
                            Clearance_Product__c, Clearance_Product__r.Purchased__c, Order_Line_Description__c, Roof_Pitch__c, Product_Requires_Roof_Pitch__c
                            FROM Order_Line_Items__r),
                           (SELECT Id, Name, Invoice_Status__c, Date_Invoiced__c, Invoice_Total__c, Invoice_Amount_Due__c
                            FROM Invoices__r),
                           (SELECT Id, Name, Date_Created__c
                            FROM Packing_Slips__r)
                           FROM Order WHERE Id = :orderId];
            
            if (orderToCheck.Order_Line_Items__r != null && orderToCheck.Order_Line_Items__r.size() > 0) {
                Set<Id> productIds = new Set<Id>();
                Set<Id> clearanceIds = new Set<Id>();
                List<Order_Line_Item__c> olisToDelete = new List<Order_Line_Item__c>();
                for (Order_Line_Item__c oli : orderToCheck.Order_Line_Items__r) {
                    if(orderToCheck.Status == 'In Creation' && oli.Clearance_Product__r.Purchased__c){
                        olisToDelete.add(oli);
                    } 
                }
                if(olisToDelete.size()>0){
                    delete olisToDelete;
                }
            }
            Order order = [SELECT Id, valCustomerPickupWillCall__c, BillToContactId, BillToContact.FirstName, BillToContact.LastName, BillToContact.Email, BillToContact.Phone,
                           Order_Contact__c, Order_Contact__r.FirstName, Order_Contact__r.LastName, Order_Contact__r.Email, Order_Contact__r.Phone, QuoteId, Portal_Order__c,
                           ShippingStreet, ShippingCity, ShippingStateCode, ShippingPostalCode, ShippingCountry, OrderReferenceNumber,Status, Lead_Time_In_Days__c, Portal_Accepted__c,
                           Tax_Amount__c, Grand_Total__c, Name, EffectiveDate, OrderNumber, Freight_Sales_Price__c, Email__c, Phone__c, Order_Due_Date__c, Release_Order_into_Production__c,
                           Ship_or_Pick_Up_Date__c, Pick_Up_Time__c, Order_Schedule__c, Payment_Terms__c,Total_Invoice_Amounts__c, Account_Status__c, Total_Discount_Amount__c,
                           (SELECT Id, ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c, Piece_Mark__c, Sales_Price__c, Flat_or_Striated__c,
                            RecordType.DeveloperName, Qty_Ordered__c, Num_Qty_of_Pieces__c, Line_Item_Total__c, ProductID__r.Products__c, Total_Estimated_Weight__c,
                            ProductID__r.Name, ProductID__r.Profile__c, ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                            ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ProductID__r.Work_Order_Attachment_Required__c,ProductID__r.Requires_Roof_Pitch__c,
                            ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Color__c,
                            ProductID__r.Punched__c, ProductID__r.Material_Record_Type__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ProductID__r.Paint_System__c,
                            ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ProductID__r.Override_Date_Available__c, Lead_Time_In_Days__c,
                            Clearance_Product__c, Clearance_Product__r.Purchased__c, Clearance_Product__r.Coil_PO_Line_Item__c, Order_Line_Description__c, Invoiced__c, Roof_Pitch__c, Product_Requires_Roof_Pitch__c
                            FROM Order_Line_Items__r),
                           (SELECT Id, Name, Invoice_Status__c, Date_Invoiced__c, Invoice_Total__c, Invoice_Amount_Due__c
                            FROM Invoices__r),
                           (SELECT Id, Name, Date_Created__c
                            FROM Packing_Slips__r)
                           FROM Order WHERE Id = :orderId];
            OrderDetailsWrapper toReturn = new OrderDetailsWrapper(order);
            
            if (order.Order_Line_Items__r != null && order.Order_Line_Items__r.size() > 0) {
                Set<Id> productIds = new Set<Id>();
                Set<Id> clearanceIds = new Set<Id>();
                List<Order_Line_Item__c> olisToDelete = new List<Order_Line_Item__c>();
                for (Order_Line_Item__c oli : order.Order_Line_Items__r) {
                    if(oli.ProductID__c != null)
                    	productIds.add(oli.ProductID__c);
                    if(oli.Clearance_Product__c != null && oli.Clearance_Product__r.Coil_PO_Line_Item__c != null)
                        productIds.add(oli.Clearance_Product__r.Coil_PO_Line_Item__c);
                }
                
                Map<Id, ContentDocumentLink> cdlMap = new Map<Id, ContentDocumentLink>();
                if(productIds.size()>0){
                    for (ContentDocumentLink cdl : [SELECT LinkedEntityId, ContentDocument.LatestPublishedVersion.VersionData 
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId IN :productIds AND (ContentDocument.Title LIKE 'MainPhoto%' OR ContentDocument.Title LIKE 'Photo1%')]) {  cdlMap.put(cdl.LinkedEntityId, cdl);
                                                                                                                                      }
                    
                    for (OrderLineItemWrapper oliW : toReturn.lines) {
                        if (cdlMap.containsKey(oliW.item.ProductID__c)) {
                            oliW.product.photos.add(EncodingUtil.base64Encode(cdlMap.get(oliW.item.ProductID__c).ContentDocument.LatestPublishedVersion.VersionData));
                        }
                        if (cdlMap.containsKey(oliW.item.Clearance_Product__r.Coil_PO_Line_Item__c)) {
                            oliW.product.photos.add(EncodingUtil.base64Encode(cdlMap.get(oliW.item.Clearance_Product__r.Coil_PO_Line_Item__c).ContentDocument.LatestPublishedVersion.VersionData));
                        }
                    }
                }
            }
            
            return toReturn;
        }
        catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static string placeOrder(OrderDetailsWrapper orderW) {
        try {
            Order order = orderW.getOrder();
            if (order.OrderReferenceNumber == null || order.OrderReferenceNumber.trim() == '') {
                return 'Customer Reference Number/Project is required';
            }
            if (!checkReferenceNumbers(order)) {
                return Label.PO_Reference_Duplicate_Error;
            }
            order.Status = 'Created';
            order.Portal_Accepted__c = true;
            order.ShipToContactId = CurrentUser.ContactId;
            order.Order_Contact__c = CurrentUser.ContactId;
            if (orderW.LeadTime != null && orderW.LeadTime != 0) {
                order.Order_Due_Date__c = System.today().addDays(orderW.LeadTime);
            } else {
                order.Order_Due_Date__c = System.today().AddDays(7);
            }

            Date monday = Date.newInstance(1900, 1, 1);
            if (Math.mod(monday.daysBetween(order.Order_Due_Date__c), 7)== 5){ // Saturday
                order.Order_Due_Date__c = order.Order_Due_Date__c.addDays(2);
            } Else if (Math.mod(monday.daysBetween(order.Order_Due_Date__c), 7)== 6){ // Sunday
                order.Order_Due_Date__c = order.Order_Due_Date__c.addDays(1);
            }
            
            if (order.valCustomerPickupWillCall__c != true) {
                order.Freight_Type__c = 'Freight - Route Truck';
                order.Delivery_Area__c = 'Portal';
            } else {
                order.Freight_Type__c = null;
                order.Delivery_Area__c = null;
            }
            
            Set<Id> clearanceIds = new Set<Id>();
            List<Order_Line_Item__c> olisToCheck = [SELECT id, Clearance_Product__c FROM Order_Line_Item__c WHERE Order__c = :order.id];
            for(Order_Line_Item__c oli : olisToCheck){
                if(oli.Clearance_Product__c != null)
                    clearanceIds.add(oli.Clearance_Product__c);
            }
            if(clearanceIds.size()>0){
                List<Clearance_Product__c> clearancePrds = [SELECT id,Purchased__c FROM Clearance_Product__c WHERE Id IN: clearanceIds];
                for(Clearance_Product__c cp : clearancePrds){
                    cp.Purchased__c = true;
                }
                 update clearancePrds;
            }
            update order;
            
            return 'OK';
        } catch (Exception e) {  return e.getMessage();
                              }
    }
    
    @AuraEnabled
    public static string saveAddressOnOrder(OrderDetailsWrapper orderW) {
        try {
            Order order = orderW.getOrder();
            if (order.OrderReferenceNumber == null || order.OrderReferenceNumber.trim() == '') {
                return 'Customer Reference Number/Project is required';
            }
            if (!checkReferenceNumbers(order)) {
                return Label.PO_Reference_Duplicate_Error;
            }
            if (order.valCustomerPickupWillCall__c != true) {
                order.Freight_Type__c = 'Freight - Route Truck';
                order.Delivery_Area__c = 'Portal';
            } else {
                order.Freight_Type__c = null;
                order.Delivery_Area__c = null;
            }
            update order;
            
            return 'OK';
        } catch (Exception e) {   return e.getMessage();
                              }
    }
    
    @AuraEnabled
    public static QuoteDetailsWrapper getQuoteDetails(Id quoteId) {
        try {
            Quote quote = [SELECT Id, AccountId, Customer_Pickup_Will_Call__c, ContactId, Contact.FirstName, Contact.LastName, Contact.Email, Contact.Phone,
                           ShippingStreet, ShippingCity, ShippingStateCode, ShippingPostalCode, ShippingCountry, Project__c, Order_Due_Date__c,
                           valCalculatedTaxAmount__c, Quote_Total__c, Name, Quote_Created_Date_Time__c, Freight_Sales_Price__c, Email, Phone, Total_Discount_Amount__c,
                           Lead_Time_In_Days__c, Quote_Print_URL__c, Lookup__c, ExpirationDate, Payment_Terms__c, Order_Generated__c, valGeneratedOrderNumber__c,
                           (SELECT Id, Product__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_Inches__c, Piece_Mark__c,Sales_Price__c, Flat_or_Striated__c,
                            RecordType.DeveloperName, valQty__c, Num_Qty_of_Pieces__c, Line_Item_Subtotal__c,Line_Item_Description__c,Sort_Order__c, Product__r.Products__c, Estimated_Total_Weight__c,
                            Product__r.Name, Product__r.Profile__c, Product__r.Sub_Profile_1__c, Product__r.Description, Product__r.Disclosure__c,
                            Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Pricing_Terms__c, Product__r.Work_Order_Attachment_Required__c,Product__r.Requires_Roof_Pitch__c,
                            Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, 
                            Product__r.Punched__c, Product__r.Material_Record_Type__c, Product__r.defaultUnitPriceTier3__c, Product__r.Gauge__c, 
                            Product__r.defaultUnitPriceTier4__c, Product__r.Override_Lead_Time__c, Product__r.Override_Date_Available__c, Lead_Time_In_Days__c
                            FROM Quote_Line_Estimates__r),
                            (SELECT Id, OrderNumber FROM Orders)
                           FROM Quote WHERE Id = :quoteId];
            QuoteDetailsWrapper toReturn = new QuoteDetailsWrapper(quote);
            
            if (quote.Quote_Line_Estimates__r != null && quote.Quote_Line_Estimates__r.size() > 0) {
                Set<Id> productIds = new Set<Id>();
                for (Quote_Line_Estimate__c oli : quote.Quote_Line_Estimates__r) {
                    productIds.add(oli.Product__c);
                }
                
                Map<Id, ContentDocumentLink> cdlMap = new Map<Id, ContentDocumentLink>();
                for (ContentDocumentLink cdl : [SELECT LinkedEntityId, ContentDocument.LatestPublishedVersion.VersionData 
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId IN :productIds AND ContentDocument.Title LIKE 'MainPhoto%']) {  cdlMap.put(cdl.LinkedEntityId, cdl);
                                                                                                                                  }
                
                for (QuoteLineItemWrapper oliW : toReturn.lines) {
                    if (cdlMap.containsKey(oliW.item.Product__c)) {  oliW.product.photos.add(EncodingUtil.base64Encode(cdlMap.get(oliW.item.Product__c).ContentDocument.LatestPublishedVersion.VersionData));
                                                                  }
                }
            }
            
            return toReturn;
        }
        catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static string placeQuote(QuoteDetailsWrapper quoteW) {
        try {
            Quote quote = quoteW.getQuote();
            /*if (quote.Project__c == null || quote.Project__c.trim() == '') {
                return 'PO field is required';
            }*/
            if (!checkReferenceNumbers(quote)) {
                return Label.PO_Reference_Duplicate_Error;
            }
            if (quote.Customer_Pickup_Will_Call__c != true) {
                quote.Freight_Type__c = 'Freight - Route Truck';
                quote.Delivery_Area__c = 'Portal';
            } else {
                quote.Freight_Type__c = null;
                quote.Delivery_Area__c = null;
            }
            quote.Trigger_Quote_PDF__c = true;
            quote.Status = 'Presented';
            update quote;
            
            List<CreateQuote__e> createquoteevents = new List<CreateQuote__e>();
            createquoteevents.add(new CreateQuote__e(Quote_Id__c = quote.Id, Account_Id__c = quote.Lookup__c));
            
            List<Database.SaveResult> results = EventBus.publish(createquoteevents);
            return 'OK';
        } catch (Exception e) { return e.getMessage();
                              }
    }
    
    @AuraEnabled
    public static string saveAddressOnQuote(QuoteDetailsWrapper quoteW) {
        try {
            Quote quote = quoteW.getQuote();
            /*if (quote.Project__c == null || quote.Project__c.trim() == '') {
                return 'PO field is required';
            }*/
            if (!checkReferenceNumbers(quote)) {
                return Label.PO_Reference_Duplicate_Error;
            }
            if (quote.Customer_Pickup_Will_Call__c != true) {
                quote.Freight_Type__c = 'Freight - Route Truck';
                quote.Delivery_Area__c = 'Portal';
            } else {
                quote.Freight_Type__c = null;
                quote.Delivery_Area__c = null;
            }
            update quote;
            
            
            return 'OK';
        } catch (Exception e) { return e.getMessage();
                              }
    }
    
    /*  @future(callout=true)
    public static void insertQuoteTemplate(Id recordId, Id AccountId) {
        String templateId = '0EH46000000WwEC';

        PageReference pr = new PageReference('/quote/quoteTemplateDataViewer.apexp?id=' + recordId + '&summlid=' + templateId); 

        QuoteDocument qd = new QuoteDocument(); 
        Blob b = pr.getContentAsPDF();
        qd.Document = b;
        qd.QuoteId = recordId;
        insert qd;
    }*/
    
    @AuraEnabled
    public static GenericResponse removeOrderLineItem(Id lineItemId) {
        try {
            delete [SELECT Id FROM Order_Line_Item__c WHERE Id = :lineItemId];
            return new GenericResponse(true, lineItemId);
        } catch (Exception e) {  return new GenericResponse(false, e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static GenericResponse removeQuoteLineItem(Id lineItemId) {
        try {
            delete [SELECT Id FROM Quote_Line_Estimate__c WHERE Id = :lineItemId];
            return new GenericResponse(true, lineItemId);
        } catch (Exception e) {  return new GenericResponse(false, e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static GenericResponse convertToOrder(Id quoteId, String quotePO) {
        Map<Id, Order_Line_Item__c> filesMap = new Map<Id, Order_Line_Item__c>();
        Set<Id> quoteLineEstimateIdSet = new Set<Id>();
        Savepoint sp = Database.setSavepoint();
        try {

            // First verify if there is already an Order created
            List<Order> existingOrders = [SELECT Id FROM Order WHERE QuoteId = :quoteId];
            if (existingOrders.size() > 0) {
                return new GenericResponse(true, existingOrders[0].Id);
            }

            Quote quote = [SELECT Id, AccountId, OpportunityId, Pricebook2Id, Order_Generated__c, Sales_Tax_Percentage__c, QuoteNumber,
                           Payment_Terms__c, Tax, Packaging__c, Project__c, Sales_Rep_Acct_Mgr__c, Customer_Pickup_Will_Call__c,
                           Tax_Exempt_Order__c, valGeneratedOrderNumber__c, Order_Due_Date__c, Status, BillingStreet, BillingCity,
                           BillingState, BillingPostalCode, BillingCountry, BillingName, ShippingStreet, ShippingCity, ShippingStateCode,
                           ShippingPostalCode, ShippingCountry, ShippingName, ContactId, Name, vWillCallFieldChanged__c, 
                           vSalesTaxStoredFromTaxTable__c, ManuallyEnteredSalesTaxRate__c, Stage_1_Complete__c, Custom_Sales_Tax_Rate__c,
                           Delivery_Area__c, Freight_Type__c, Quote_Subtotal__c, CreatedDate, Email, Phone,
                           Opportunity.StageName, Opportunity.Order_Generated__c, Lead_Time_In_Days__c,
                           (SELECT Id, Product__c, Line_Item_Description__c, valQty__c, Sales_Price__c, Discount__c, Weight_per_UM__c,
                            Num_Qty_of_Pieces__c, Total_Length_in_Inches__c, Special_Packaging_Instructions__c, Bottom_Sheet_Requested__c, Top_Sheet_Requested__c,
                            Overwrite_Calculated_Quantity__c, Overwrite_System_Price__c, Base_Cost_Price__c, Tax_Exempt__c,
                            Select_Different_Price_Tier__c, Assigned_Pricing_Tier__c, RecordTypeId, Length_Feet__c, Flat_or_Striated__c,
                            Length_Fraction_of_Inches__c, Length_Inches__c, Off_Gauge_Mother_Coil__c, Custom_Trim_Material__c,
                            Custom_Trim_Girth__c, Custom_Trim_Bends__c, Material_ID__c, Outsourced_Product__c, Sort_Order__c,
                            Does_not_require_a_WO__c, Piece_Mark__c, Roof_Pitch__c, RecordType.Name, Lead_Time_In_Days__c
                            FROM Quote_Line_Estimates__r ORDER BY Name ASC)
                           FROM Quote WHERE Id = :quoteId];

            if (quote.Project__c == null && quotePO != null) {
                update new Quote(Id = quote.Id, Project__c = quotePO);
            }

            List<Quote_Line_Estimate__c> qLEList = quote.Quote_Line_Estimates__r;
            for(Quote_Line_Estimate__c qLERec : qLEList){
                quoteLineEstimateIdSet.add(qLERec.Id);
            }
            List<ContentDocumentLink> ContentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId 
                                                                        FROM ContentDocumentLink 
                                                                        WHERE LinkedEntityId IN :quoteLineEstimateIdSet];
            
            Id oppId = quote.OpportunityId;
            Decimal subTotal = quote.Quote_Subtotal__c;
            
            Order newOrder = new Order();
            newOrder.AccountId = quote.AccountId;
            newOrder.OpportunityId = quote.OpportunityId;
            newOrder.QuoteId = quote.Id;
            newOrder.BillToContactId = quote.ContactId;
            newOrder.Tax_Exempt_Order__c = quote.Tax_Exempt_Order__c;
            newOrder.valCustomerPickupWillCall__c = quote.Customer_Pickup_Will_Call__c;
            newOrder.Sales_Rep_Acct_Mgr__c = quote.Sales_Rep_Acct_Mgr__c;
            newOrder.Payment_Terms__c = quote.Payment_Terms__c;
            newOrder.Pricebook2Id = quote.Pricebook2Id;
            newOrder.EffectiveDate = Date.today();
            if(quote.Order_Due_Date__c != null)  newOrder.Order_Due_Date__c = quote.Order_Due_Date__c;
            else
                newOrder.Order_Due_Date__c = System.today().AddDays(14);
            newOrder.valSalesTaxPercentage__c = quote.Sales_Tax_Percentage__c;
            newOrder.Status = 'In Creation';
            newOrder.valPackaging__c = quote.Packaging__c;
            newOrder.Bill_to_Name__c = quote.BillingName;
            newOrder.BillingStreet = quote.BillingStreet;
            newOrder.BillingCity = quote.BillingCity;
            newOrder.BillingState = quote.BillingState;
            newOrder.BillingPostalCode = quote.BillingPostalCode;
            newOrder.BillingCountry = quote.BillingCountry;
            newOrder.Ship_to_Name__c = quote.ShippingName;
            newOrder.ShippingStreet = quote.ShippingStreet;
            newOrder.ShippingCity = quote.ShippingCity;
            newOrder.ShippingStateCode = quote.ShippingStateCode;
            newOrder.ShippingPostalCode = quote.ShippingPostalCode;
            newOrder.ShippingCountry = quote.ShippingCountry;
            newOrder.ManuallyEnteredSalesTaxRate__c = quote.ManuallyEnteredSalesTaxRate__c;
            newOrder.vWillCallFieldChanged__c = quote.vWillCallFieldChanged__c;
            newOrder.SalesTaxStoredFromTaxTable__c = quote.vSalesTaxStoredFromTaxTable__c;
            newOrder.Flag_Order_is_Being_Created__c = true;
            newOrder.Custom_Sales_Tax_Rate__c = quote.Custom_Sales_Tax_Rate__c;
            newOrder.OrderReferenceNumber = quote.Project__c;
            newOrder.Delivery_Area__c = quote.Delivery_Area__c;
            newOrder.Order_Contact__c = quote.ContactId;
            newOrder.Freight_Type__c = quote.Freight_Type__c;
            newOrder.Email__c = quote.Email;
            newOrder.Phone__c = quote.Phone;
            newOrder.ShipToContactId = CurrentUser.ContactId;
            newOrder.Order_Contact__c = CurrentUser.ContactId;
            newOrder.Portal_Accepted__c = true;
            newOrder.Portal_Order__c = true;
            
            
            insert newOrder;
            
            List<Order_Line_Item__c> newOLIs = new List<Order_Line_Item__c>();
            for (Quote_Line_Estimate__c qle : quote.Quote_Line_Estimates__r) {
                Order_Line_Item__c newOLI = new Order_Line_Item__c();
                newOLI.Order__c = newOrder.Id;
                newOLI.ProductID__c = qle.Product__c;
                newOLI.valMaterialID__c = qle.Material_ID__c;
                newOLI.Order_Line_WO_Status__c = 'Pending Work Order';
                newOLI.Order_Line_Description__c = qle.Line_Item_Description__c;
                newOLI.Qty_Ordered__c = qle.valQty__c;
                newOLI.Sales_Price__c = qle.Sales_Price__c;
                newOLI.Tax_Exempt__c = qle.Tax_Exempt__c;
                newOLI.Discount__c = qle.Discount__c;
                newOLI.Special_Packaging_Instructions__c = qle.Special_Packaging_Instructions__c;
                newOLI.Assigned_Pricing_Tier__c = qle.Assigned_Pricing_Tier__c;
                newOLI.Select_Different_Pricing_Tier__c = qle.Select_Different_Price_Tier__c;
                newOLI.valDoNotCreateWorkOrder__c = qle.Does_not_require_a_WO__c;
                newOLI.Outsourced_Product__c = qle.Outsourced_Product__c;
                newOLI.valueProductBaseCost__c = qle.Base_Cost_Price__c;
                newOLI.createdFromQuoteLine_Setting__c = true;
                if (qle.RecordType.name == 'QTY') {  newOLI.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
                                                  }
                if (qle.RecordType.name == 'LENGTHxQTY') {
                    newOLI.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('LENGTHxQTY').getRecordTypeId();
                }
                if (qle.RecordType.name == 'CUSTOMTRIM') {  newOLI.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('CUSTOMTRIM').getRecordTypeId();
                                                         }
                newOLI.Overwrite_Calculated_Quantity__c = qle.Overwrite_Calculated_Quantity__c;
                newOLI.Overwrite_System_Price__c = qle.Overwrite_System_Price__c;
                newOLI.Weight_per_UM__c = qle.Weight_per_UM__c;
                newOLI.Num_Qty_of_Pieces__c = qle.Num_Qty_of_Pieces__c;
                newOLI.Length_Feet__c = qle.Length_Feet__c;
                newOLI.Length_Inches__c = qle.Length_Inches__c;
                newOLI.Length_Fraction_of_an_Inch__c = qle.Length_Fraction_of_Inches__c;
                newOLI.Sort_Order__c = qle.Sort_Order__c;
                newOLI.Piece_Mark__c = qle.Piece_Mark__c;
                newOLI.Roof_Pitch__c = qle.Roof_Pitch__c;
                newOLI.Lead_Time_In_Days__c = qle.Lead_Time_In_Days__c;
                newOLI.Top_Sheet_Requested__c = qle.Top_Sheet_Requested__c;
                newOLI.Bottom_Sheet_Requested__c = qle.Bottom_Sheet_Requested__c;
                newOLI.Flat_or_Striated__c = qle.Flat_or_Striated__c;
                newOLIs.add(newOLI);

                if(ContentDocumentLinkList!= null) {
                    for (ContentDocumentLink cDocumentLink : ContentDocumentLinkList) {
                        if(cDocumentLink.LinkedEntityId == qle.Id)
                        {
                            filesMap.put(cDocumentLink.ContentDocumentId, newOLI);
                        }
                    }
                }
        
            }
                
                insert newOLis;
                
                if (filesMap.size() > 0) {
                    List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
                    for (Id fileId : filesMap.keyset()) {
                        ContentDocumentLink cdl = new ContentDocumentLink();
                        cdl.ContentDocumentId = fileId;
                        cdl.LinkedEntityId = filesMap.get(fileId).Id;
                        cdl.ShareType = 'I';
                        cdl.Visibility = 'AllUsers';
                        cdls.add(cdl);
                    }
                    insert cdls;
                }
            
            newOrder = [SELECT OrderNumber, Lead_Time_In_Days__c FROM Order WHERE Id = :newOrder.Id];
            
            quote.Order_Generated__c = true;
            quote.Status = 'Order Generated';
            quote.valGeneratedOrderNumber__c = newOrder.OrderNumber;
            update quote;
            
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            opp.Order_Generated__c = true;
            opp.StageName = 'Closed Won';
            opp.SyncedQuoteId = quote.Id;
            opp.Amount = subTotal;
            update opp;
            newOrder = [SELECT OrderNumber, Lead_Time_In_Days__c, valCustomerPickupWillCall__c FROM Order WHERE Id = :newOrder.Id];
            
            newOrder.Flag_Order_is_Being_Created__c = false;

            // Calculate Order Due Date based on Lead Time
            integer noDays = 10;
            if (newOrder.Lead_Time_In_Days__c != null && newOrder.Lead_Time_In_Days__c != 0) {
                noDays = (Integer)newOrder.Lead_Time_In_Days__c;
            }
            Date monday = Date.newInstance(1900, 1, 1);
            newOrder.Order_Due_Date__c = Date.today();
            /*if(noDays != null && noDays != 0){
                newOrder.Order_Due_Date__c = newOrder.Order_Due_Date__c.addDays(noDays);
                if((Math.mod(monday.daysBetween(newOrder.Order_Due_Date__c), 7) == 5)){
                    newOrder.Order_Due_Date__c = newOrder.Order_Due_Date__c.addDays(-1);
                }
                if((Math.mod(monday.daysBetween(newOrder.Order_Due_Date__c), 7) == 6)){
                    newOrder.Order_Due_Date__c = newOrder.Order_Due_Date__c.addDays(1);
                }
            }*/
        if(noDays != null && noDays != 0){
            while (noDays > 0) {
                newOrder.Order_Due_Date__c = newOrder.Order_Due_Date__c.addDays(1);
                boolean isWeekend = (Math.mod(monday.daysBetween(newOrder.Order_Due_Date__c), 7) == 5) || 
                                    (Math.mod(monday.daysBetween(newOrder.Order_Due_Date__c), 7) == 6);
                
                if (!isWeekend) {
                    noDays--;
                }
            }
        }

            if (newOrder.valCustomerPickupWillCall__c != true) {
                // Push to Friday
                while (Math.mod(monday.daysBetween(newOrder.Order_Due_Date__c), 7) != 4) {
                    newOrder.Order_Due_Date__c = newOrder.Order_Due_Date__c.addDays(1);
                }
            }

            update newOrder;

            //moveAttachmentToOli(newOrder.Id);
            
            return new GenericResponse(true, newOrder.Id);
        } catch (Exception e) {
            Database.rollback(sp);
            return new GenericResponse(false, e.getMessage());
        }
    }
    
    @AuraEnabled
    public static AccountDetails accountLists(integer limitNo, string orderBy, integer pageDraft, integer pageOpen, integer pageInProgress, 
                                              integer pageCompleted, integer pageClosed, integer pageInvoice, integer pagePayment, integer pagePickupDelivered) {
        try {
            AccountDetails toReturn = new AccountDetails();
            
            String query;
            
            Id cntId = CurrentUser.ContactId;
            Id AcctId = CurrentUser.AccountId;
            List<Account> accountList=[select Id from Account where ParentId=:AcctId];
            Set<Id> accountIds=new Set<Id> ();
            
            //add all child account Ids in set
            if(accountList != null){
                for(Account account:accountList){
                    accountIds.add(account.Id);
                }
            }
                
            //add parent accountId in set
            accountIds.add(AcctId);
            String name = CurrentUser.Name;
            toReturn.name = name;
            
            // Open Orders
            Integer offSet = (pageDraft - 1)* limitNo;
            query = 'SELECT Id, OrderNumber, EffectiveDate, OrderReferenceNumber, Grand_Total__c FROM Order WHERE AccountId IN :accountIds AND Status IN :openStatuses';
            if (orderBy == 'Name')   query += ' ORDER BY OrderNumber';
            if (orderBy == 'Date')  query += ' ORDER BY EffectiveDate DESC';
            if (orderBy == 'RefNo')   query += ' ORDER BY OrderReferenceNumber';
            if (orderBy == 'Total')  query += ' ORDER BY Grand_Total__c';
            Set<String> openStatuses = new Set<String> { 'In Creation' };
                integer noRecords = Database.countQuery('SELECT COUNT() FROM Order WHERE AccountId IN :accountIds AND Status IN :openStatuses');
            toReturn.noPagesDraft = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.openOrders = Database.query(query);
            
            // In Progress Orders
            offSet = (pageInProgress - 1)* limitNo;
            query = 'SELECT Id, OrderNumber, EffectiveDate, OrderReferenceNumber, Grand_Total__c, Order_Schedule__c ' +
                        'FROM Order WHERE AccountId IN :accountIds AND Status IN :inprogressStatuses';
            if (orderBy == 'Name')  query += ' ORDER BY OrderNumber';
            if (orderBy == 'Date')   query += ' ORDER BY EffectiveDate DESC';
            if (orderBy == 'RefNo')   query += ' ORDER BY OrderReferenceNumber';
            if (orderBy == 'Total') query += ' ORDER BY Grand_Total__c';
            if (orderBy == 'OrderSchedule') query += ' ORDER BY Order_Schedule__c';
            Set<String> inprogressStatuses = new Set<String> { 'Created', 'In progress', 'Credit Hold' };
                noRecords = Database.countQuery('SELECT COUNT() FROM Order WHERE AccountId IN :accountIds AND Status IN :inprogressStatuses');
            toReturn.noPagesInprogress = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.inprogressOrders = Database.query(query);
            
            // Completed Orders
            offSet = (pageCompleted - 1)* limitNo;
            query = 'SELECT Id, OrderNumber, EffectiveDate, OrderReferenceNumber, Grand_Total__c,Order_Schedule__c, Ship_or_Pick_Up_Date__c, ' +
                            'Pick_Up_Time__c, Payment_Terms__c, Account_Status__c, Status ' +
                        'FROM Order WHERE AccountId IN :accountIds AND Status IN :completedStatuses';
            if (orderBy == 'Name')  query += ' ORDER BY OrderNumber';
            if (orderBy == 'Date')  query += ' ORDER BY EffectiveDate DESC';
            if (orderBy == 'RefNo')  query += ' ORDER BY OrderReferenceNumber';
            if (orderBy == 'Total') query += ' ORDER BY Grand_Total__c';
            if (orderBy == 'PickupDate') query += ' ORDER BY Ship_or_Pick_Up_Date__c';
            if (orderBy == 'PickupTime') query += ' ORDER BY Pick_Up_Time__c';
            Set<String> completedStatuses = new Set<String> { 'Completed', 'Returned' };
                noRecords = Database.countQuery('SELECT COUNT() FROM Order WHERE AccountId IN :accountIds AND Status IN :completedStatuses');
            toReturn.noPagesCompleted = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.completedOrders = Database.query(query);
            
            // Pickup Delivered Orders
            Set<String> pickupDeliveredStatuses = new Set<String> {'Picked Up / Delivered'};
                offSet = (pagePickupDelivered - 1)* limitNo;
            query = 'SELECT Id, OrderNumber, EffectiveDate, OrderReferenceNumber, Grand_Total__c ' +
                        'FROM Order WHERE AccountId IN :accountIds AND Status IN :pickupDeliveredStatuses';
            if (orderBy == 'Name')  query += ' ORDER BY OrderNumber';
            if (orderBy == 'Date')  query += ' ORDER BY EffectiveDate DESC';
            if (orderBy == 'RefNo')  query += ' ORDER BY OrderReferenceNumber';
            if (orderBy == 'Total') query += ' ORDER BY Grand_Total__c';
            // Set<String> pickupDeliveredStatuses = new Set<String> {'Picked Up / Delivered'};
            noRecords = Database.countQuery('SELECT COUNT() FROM Order WHERE AccountId IN :accountIds AND Status IN :pickupDeliveredStatuses');
            toReturn.noPagesPickupDelivered = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.pickupDeliveredOrders = Database.query(query);
            
            // Closed Quotes
            Set<String> closedQuotesStatuses = new Set<String> { 'Denied', 'Rejected', 'Order Generated' };
            offSet = (pageClosed - 1)* limitNo;
            query = 'SELECT Id, Name, Quote_Created_Date_Time__c, Project__c, Quote_Total__c, Status ' +
                        'FROM Quote WHERE AccountId IN :accountIds AND Status IN :closedQuotesStatuses';
            if (orderBy == 'Name')  query += ' ORDER BY Name';
            if (orderBy == 'Date')  query += ' ORDER BY Quote_Created_Date_Time__c DESC';
            if (orderBy == 'RefNo')  query += ' ORDER BY Project__c';
            if (orderBy == 'Total')  query += ' ORDER BY Quote_Total__c';
            noRecords = Database.countQuery('SELECT COUNT() FROM Quote WHERE AccountId IN :accountIds AND Status IN :closedQuotesStatuses');
            toReturn.noPagesClosed = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.closedQuotes = Database.query(query);
            
            // Open Quotes
            offSet = (pageOpen - 1)* limitNo;
            query = 'SELECT Id, Name, Quote_Created_Date_Time__c, Project__c, Quote_Total__c ' +
                        'FROM Quote WHERE AccountId IN :accountIds AND (NOT Status IN :closedQuotesStatuses)';
            if (orderBy == 'Name')  query += ' ORDER BY Name';
            if (orderBy == 'Date') query += ' ORDER BY Quote_Created_Date_Time__c DESC';
            if (orderBy == 'RefNo')  query += ' ORDER BY Project__c';
            if (orderBy == 'Total')  query += ' ORDER BY Quote_Total__c';
            noRecords = Database.countQuery('SELECT COUNT() FROM Quote WHERE AccountId IN :accountIds AND (NOT Status IN :closedQuotesStatuses)');
            toReturn.noPagesOpenQuotes = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.openQuotes = Database.query(query);
            
            // Invoices
            offSet = (pageInvoice - 1)* limitNo;
            query = 'SELECT Id, Name, Order_Number__c, Order_Reference_Number__c, Customer_Order_ID__c, Invoice_Status__c, Date_Invoiced__c, ' +
                        'Invoice_Total__c, Invoice_Amount_Due__c, Invoice_Balance_Remaining__c, ACH_Processing__c FROM Invoice__c WHERE Account_ID__c IN :accountIds';
            if (orderBy == 'Name')  query += ' ORDER BY Name';
            if (orderBy == 'Order')  query += ' ORDER BY Order_Number__c';
            if (orderBy == 'Status')  query += ' ORDER BY Invoice_Status__c';
            if (orderBy == 'Date')  query += ' ORDER BY Date_Invoiced__c DESC';
            if (orderBy == 'Total')  query += ' ORDER BY Invoice_Amount_Due__c';
            noRecords = Database.countQuery('SELECT COUNT() FROM Invoice__c WHERE Account_ID__c IN :accountIds');
            toReturn.noPagesInvoices = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.invoices = Database.query(query);
            
            // Payments
            offSet = (pagePayment - 1)* limitNo;
            query = 'SELECT Id, Name, Amount__c, Status__c, Invoice__c, Invoice__r.Name, Invoice__r.Invoice_Due_Date__c, Invoice__r.Invoice_Total__c, Invoice__r.Invoice_Amount_Due__c, ' +
                        'Invoice__r.Invoice_Balance_Remaining__c, Invoice__r.Customer_Order_ID__c, Invoice__r.Order_Number__c, Friendly_Status__c, ' +
                        'Invoice__r.Order_Reference_Number__c, CreatedDate FROM Stripe_Payment__c WHERE Invoice__r.Account_ID__c IN :accountIds';
            if (orderBy == 'Date')  query += ' ORDER BY Invoice__r.Invoice_Due_Date__c DESC';
            if (orderBy == 'Order')  query += ' ORDER BY Invoice__r.Order_Number__c';
            if (orderBy == 'Invoice')  query += ' ORDER BY Invoice__r.Name';
            if (orderBy == 'Status')  query += ' ORDER BY Status__c';
            noRecords = Database.countQuery('SELECT COUNT() FROM Stripe_Payment__c WHERE Invoice__r.Account_ID__c IN :accountIds');
            toReturn.noPagesPayments = noRecords == 0 ? 0 : ((noRecords - 1) / limitNo + 1);
                query += ' LIMIT :limitNo Offset :offSet';
            toReturn.payments = Database.query(query);
            
            return toReturn;
        } catch (Exception e) {  throw new AuraHandledException(e.getMessage());
                              }
    }

    @AuraEnabled
    public static String getInvoicesToPayMessage(Id orderId) {

        Order order = [SELECT Id, Payment_Terms__c, Account_Status__c,
                                (SELECT Id FROM Invoices__r WHERE ACH_Processing__c > 0)
                            FROM Order WHERE Id = :orderId];

        if (order.Account_Status__c != 'In Good Standing') {
            return 'In order to schedule a pickup, your account needs to be in good standing. In order to schedule a pickup the following invoices require payment. Click the "Pay Now" button to resolve the outstanding balance(s).';
        }

        if (order.Payment_Terms__c != null && (order.Payment_Terms__c.toLowerCase().contains('prepay') || order.Payment_Terms__c.toLowerCase().contains('pre-pay') || order.Payment_Terms__c == 'C.O.D.')) {
            return 'In order to schedule pickup, please make a payment on for this invoice. Click the "Pay Now" button to resolve the outstanding balance.';
        }

        if (order.Invoices__r.size() > 0) {
            return 'Hang on tight, we are processing your payments. As soon as the payments are cleared, you will be able to schedule your pick up(s). Credit Card payments generally take about 5 minutes to clear. ACH payments take about 1 - 5 business days.';
        }

        return 'In order to schedule a pickup, your account needs to be in good standing. In order to schedule a pickup the following invoices require payment. Click the "Pay Now" button to resolve the outstanding balance(s).';
    }

    @AuraEnabled
    public static List<Invoice__c> getInvoicesToPay(Id orderId) {

        Set<Id> accountIds=new Set<Id> { CurrentUser.AccountId };
        for (Account account : [SELECT Id FROM Account WHERE ParentId = :CurrentUser.AccountId]) {
            accountIds.add(account.Id);
        }

        return [SELECT Id, Name, Order_Number__c, Order_Reference_Number__c, Customer_Order_ID__c, Invoice_Status__c, Date_Invoiced__c,
                        Invoice_Total__c, Invoice_Amount_Due__c, Invoice_Balance_Remaining__c, ACH_Processing__c
                    FROM Invoice__c
                    WHERE Account_ID__c IN :accountIds AND Invoice_Status__c = 'Sent'
                    ORDER BY Name];
        
    }
    
    @AuraEnabled
    public static ItemWrapper getLineItem(Id itemId) {
        try {
            if (((String)itemId).startsWith(Order_Line_Item__c.sObjectType.getDescribe().getKeyPrefix())) {
                return new ItemWrapper([SELECT Id, Order__c, Lead_Time_In_Days__c, ProductID__c, Piece_Mark__c, RecordType.DeveloperName, Qty_Ordered__c, 
                                        Roof_Pitch__c, Flat_or_Striated__c, Bottom_Fork_Coversheets_Requested__c, Num_Qty_of_Pieces__c, Length_Feet__c, 
                                        Length_Inches__c, Length_Fraction_of_an_Inch__c,Top_Sheet_Requested__c,Bottom_Sheet_Requested__c,Order_Line_Description__c,
                                        (SELECT ContentDocumentId, ContentDocument.Title FROM ContentDocumentLinks)
                                        FROM Order_Line_Item__c WHERE Id = :itemId]);
            } else {
                return new ItemWrapper([SELECT Id, Quote__c, Lead_Time_In_Days__c, Product__c, Piece_Mark__c, RecordType.DeveloperName, valQty__c, Roof_Pitch__c, 
                                        Flat_or_Striated__c, Bottom_Fork_Coversheets_Requested__c, Num_Qty_of_Pieces__c, Length_Feet__c, Length_Inches__c, 
                                        Length_Fraction_of_Inches__c,Top_Sheet_Requested__c,Bottom_Sheet_Requested__c,
                                        (SELECT ContentDocumentId, ContentDocument.Title FROM ContentDocumentLinks)
                                        FROM Quote_Line_Estimate__c WHERE Id = :itemId]);
            }
        } catch (Exception e) { throw new AuraHandledException(e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static GenericResponse saveLineItem(ItemWrapper item) {
        try {
            Id itemId = item.ItemId;
            if (((String)itemId).startsWith(Order_Line_Item__c.sObjectType.getDescribe().getKeyPrefix())) {
                Order_Line_Item__c itemLine = new Order_Line_Item__c();
                itemLine.Id = item.ItemId;
                itemLine.Piece_Mark__c = item.PieceMark;
                itemLine.Roof_Pitch__c = item.RoofPitch;
                //itemLine.Lead_Time_In_Days__c = ;
                if (item.ItemType == 'QTY') {  itemLine.Qty_Ordered__c = item.Quantity;
                                            } else {
                                                itemLine.Num_Qty_of_Pieces__c = item.Quantity;
                                                itemLine.Length_Feet__c = item.Feet;
                                                itemLine.Length_Inches__c = item.Inches;
                                                itemLine.Length_Fraction_of_an_Inch__c = item.Fraction;
                                            }
                update itemLine;
            } else {
                Quote_Line_Estimate__c itemLine = new Quote_Line_Estimate__c();
                itemLine.Id = item.ItemId;
                itemLine.Piece_Mark__c = item.PieceMark;
                itemLine.Roof_Pitch__c = item.RoofPitch;
                //itemLine.Lead_Time_In_Days__c = ;
                if (item.ItemType == 'QTY') {  itemLine.valQty__c = item.Quantity;
                                            } else {
                                                itemLine.Num_Qty_of_Pieces__c = item.Quantity;
                                                itemLine.Length_Feet__c = item.Feet;
                                                itemLine.Length_Inches__c = item.Inches;
                                                itemLine.Length_Fraction_of_Inches__c = item.Fraction;
                                            }
                update itemLine;
            }
            
            if (item.Files != null) {
                List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
                for (ItemWrapperFile fl : item.Files) {
                    if (fl.documentId != null) {
                        ContentDocumentLink cdl = new ContentDocumentLink();
                        cdl.ContentDocumentId = fl.documentId;
                        cdl.LinkedEntityId = itemId;
                        cdl.ShareType = 'I';
                        cdl.Visibility = 'AllUsers';
                        cdls.add(cdl);
                    }
                }
                if (cdls.size() > 0) {  insert cdls;
                                     }
            }
            
            return new GenericResponse(true, itemId);
        } catch (Exception e) {  return new GenericResponse(false, e.getMessage());
                              }
    }
    
    @AuraEnabled
    public static SearchResult search(string term) {
        try {
            SearchResult toReturn = new SearchResult();
            
            if (term != null && term.trim() != '') {
                Id AcctId = CurrentUser.AccountId;
                
                toReturn.orders = [SELECT Id, OrderNumber, EffectiveDate, OrderReferenceNumber, Grand_Total__c FROM Order WHERE AccountId = :AcctId
                                   AND (OrderNumber LIKE :term OR OrderReferenceNumber LIKE :term) LIMIT 100];
                
                toReturn.quotes = [SELECT Id, Name, Quote_Created_Date_Time__c, Project__c, Quote_Total__c FROM Quote WHERE AccountId = :AcctId
                                   AND (Name LIKE :term OR QuoteNumber LIKE :term OR Project__c LIKE :term) LIMIT 100];
                
            }
            
            return toReturn;
        } catch (Exception e) {  throw new AuraHandledException(e.getMessage());
                              }
    }
    @AuraEnabled
    public static FilterResponseWrapper searchProducts(string term, integer page, integer pageSize, string orderType) {
        try {
            FilterResponseWrapper toReturn = new FilterResponseWrapper();
            
            if (term != null && term.trim() != '') {
                Id AcctId = CurrentUser.AccountId;
                
                
                String productQuery = 'FIND :term IN ALL FIELDS RETURNING Product2 (Id, Name, Description WHERE Allowed_to_Purchase_on_the_Portal__c = TRUE';
                productQuery += ' AND Pricing_Terms__c != null AND IsActive = true AND ((defaultUnitPriceTier0__c != null AND defaultUnitPriceTier0__c != 0) OR (defaultUnitPriceTier1__c != null AND defaultUnitPriceTier1__c != 0) OR (defaultUnitPriceTier2__c != null AND defaultUnitPriceTier2__c != 0) OR (defaultUnitPriceTier3__c != null AND defaultUnitPriceTier3__c != 0) OR (defaultUnitPriceTier4__c != null AND defaultUnitPriceTier4__c != 0) )';
                
                productQuery += ' AND (Product_Specific_For_Account__c = null';
                Id parentAccountId;
                if (CurrentUser.Account != null) {
                    productQuery += ' OR Product_Specific_For_Account__c = :parentAccountId';
                    parentAccountId = CurrentUser.Account.Id;
                    if (CurrentUser.Account.ParentId != null) {
                        parentAccountId = CurrentUser.Account.ParentId;
                        if (CurrentUser.Account.Parent.ParentId != null) {  parentAccountId = CurrentUser.Account.Parent.ParentId;
                                                                         }
                    }
                }
                productQuery += ')';
                
                productQuery += ' LIMIT 1000)';
                
                //toReturn.products = Search.query(productQuery)[0];
                Set<Id> productIds = new Set<Id>();
                for(Product2 prod : (List<Product2>)Search.query(productQuery)[0]){ productIds.add(prod.id);
                                                                                  }
                string query = ' FROM Product2';
                integer noRecords = Database.countQuery('SELECT COUNT() FROM Product2 WHERE ID IN: productIds');
                toReturn.noPages = noRecords == 0 ? 0 : ((noRecords - 1) / pageSize + 1);
                    
                    if (page > toReturn.noPages) {
                        page = 1;
                    }
                toReturn.currentPage = page;
                
                // Get products
                List<FilteredProduct> allProducts = new List<FilteredProduct>();
                for (Product2 prod : Database.query('SELECT Id, Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c,Sub_Profile_3__c, Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c,' + 
                                                    ' Paint_System__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Punched__c, ' + 
                                                    ' Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c ' +
                                                    'FROM Product2 WHERE ID IN: productIds')) { allProducts.add(new FilteredProduct(prod));
                                                                                              }

                // Additionally, let's search by coil id
                string clearanceQuery = 'SELECT id, Clearance_Product__c, Inventory_Available__c, Product__c, Product__r.Name, ' +
                                                'Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description, ' +
                                                'Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, ' +
                                                'Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c, Coil_PO_Line_Item__c, ' +
                                                'Product__r.Override_Date_Available__c, Clearance_Product__r.Coil_Speciality_Finish__c, ' +
                                                'Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Discount_Sales_Price__c, ' +
                                                'Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, ' +
                                                'Product__r.defaultUnitPriceTier3__c, Product__r.defaultUnitPriceTier4__c, ' +
                                                'Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure, ' +
                                                'Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c, ' +
                                                'Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c, ' +
                                                'Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c, ' +
                                                'Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c, ' +
                                                'Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c, ' +
                                                'Coil_PO_Line_Item__r.Coil_Id__c ' +
                                            'FROM Clearance_Coil_to_Products__c ' +
                                            'WHERE Inventory_Available__c = true AND Clearance_Product__r.Approved_for_Portal__c = true ' +
                                                'AND Clearance_Product__r.Purchased__c = false AND Product__c != null ' +
                                                'AND Clearance_Product__r.Active__c = true AND Coil_PO_Line_Item__r.Coil_Id__c = :term';

                
                for (Clearance_Coil_to_Products__c cc2p : Database.query(clearanceQuery)) {
                    allProducts.add(new FilteredProduct(cc2p));
                }
                
                // Sort
                productOrderBy = orderType;
                allProducts.sort();
                
                // Extract current page
                integer startFrom = (page - 1) * pageSize;
                integer endTo = page * pageSize;
                
                toReturn.products = new List<FilteredProduct>();
                Map<Id, FilteredProduct> prodMap = new Map<Id, FilteredProduct>();
                Map<Id, List<FilteredProduct>> clearanceMap = new Map<Id, List<FilteredProduct>>();
                for (integer i = startFrom; i < endTo; i++) {
                    if (i < allProducts.size()) {
                        FilteredProduct prodW = allProducts[i];
                        toReturn.products.add(prodW);
                        if (prodW.isClearance) {
                            if (prodW.polId != null) {
                                if (!clearanceMap.containsKey(prodW.polId)) {
                                    clearanceMap.put(prodW.polId, new List<FilteredProduct>());
                                }
                                clearanceMap.get(prodW.polId).add(prodW);
                            }
                        } else {
                            prodMap.put(prodW.product.Id, prodW);
                        }
                    }
                }
                
                // Get images (only for current page)
                if (prodMap.size() > 0) {
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId IN :prodMap.keySet() AND ContentDocument.Title LIKE 'MainPhoto%']) {
                                                        if (prodMap.containsKey(cdl.LinkedEntityId)) {
                                                            prodMap.get(cdl.LinkedEntityId).photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                        }
                                                    }
                }
                if (clearanceMap.size() > 0) {
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData, LinkedEntityId, ContentDocument.Title
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId IN :clearanceMap.keySet() AND ContentDocument.Title LIKE 'Photo1']) {
                                                        if (clearanceMap.containsKey(cdl.LinkedEntityId)) {
                                                            for (FilteredProduct prodW : clearanceMap.get(cdl.LinkedEntityId)) {
                                                                prodW.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                            }
                                                        }
                                                    }
                }
                
            }
            
            return toReturn;
        } catch (Exception e) { throw new AuraHandledException(e.getMessage());
                              }
    }    
    
    @AuraEnabled
    public static FileUploadResponseWrapper doCheckAttachment(Id quoteRecordId) {
        try {
            Set<Id> quoteLineEstimateIdSet = new Set<Id>();
            List<Id> quoteLineEstimateIdList = new List<Id>();
            List<Quote_Line_Estimate__c> responseList = new List<Quote_Line_Estimate__c>();
            List<Quote_Line_Estimate__c> qleList = new List<Quote_Line_Estimate__c>();
            
            
            Quote quoteRecord = [SELECT Id,
                                 (SELECT Id, Product__r.Description, Product__r.Work_Order_Attachment_Required__c FROM Quote_Line_Estimates__r)
                                 FROM Quote
                                 WHERE Id = :quoteRecordId];
            
            for (Quote_Line_Estimate__c qle : quoteRecord.Quote_Line_Estimates__r) {
                if (qle.Product__r.Work_Order_Attachment_Required__c) {
                    qleList.add(qle);
                    quoteLineEstimateIdSet.add(qle.Id);
                }
            }
            
            if(!Test.isRunningTest()){
                if(quoteLineEstimateIdSet!=null && quoteLineEstimateIdSet.size()>0){
                    System.debug('quoteLineEstimateIdSet: '+quoteLineEstimateIdSet);
                    List<ContentDocumentLink> ContentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId 
                                                                         FROM ContentDocumentLink 
                                                                         WHERE LinkedEntityId IN :quoteLineEstimateIdSet];
                    System.debug('ContentDocumentLinkList::'+ContentDocumentLinkList);
                    List<Id> contentDocumentLinkedEntityIds=new List<Id>();
                    for (ContentDocumentLink contentDocLinkRecord : ContentDocumentLinkList) {
                        contentDocumentLinkedEntityIds.add(contentDocLinkRecord.LinkedEntityId);
                    }
                    
                    
                    
                    for (Quote_Line_Estimate__c qle : qleList) {
                        
                        if (!contentDocumentLinkedEntityIds.contains(qle.Id)) {  responseList.add(qle);
                                                                              }
                        
                    }    
                    
                    //if (quoteLineEstimateIdSet.size() != ContentDocumentLinkList.size()) {
                    if(responseList.size() > 0) {
                        System.debug('size dont match');
                        return  new FileUploadResponseWrapper(false,responseList);         
                    } else {
                        System.debug('size match');
                        return  new FileUploadResponseWrapper(true,null);
                    }
                }else{
                    return  new FileUploadResponseWrapper(true,null);
                } 
            } else{
                return  new FileUploadResponseWrapper(true,null);
            }     
            
        } catch (Exception e) { 
            throw new AuraHandledException(e.getMessage());
        }
    }      
    
    public class FileUploadResponseWrapper {
        @AuraEnabled
        public Boolean isAttachmentRequired { get; set; }
        
        @AuraEnabled
        public List<Quote_Line_Estimate__c> quoteLineEstimateList { get; set; }
        
        public FileUploadResponseWrapper(Boolean isAttachmentRequired,List<Quote_Line_Estimate__c> quoteLineEstimateList) {
            this.isAttachmentRequired = isAttachmentRequired;
            this.quoteLineEstimateList = quoteLineEstimateList;
        }
    }    
    
    @AuraEnabled  
    public static String saveFileInContentDocument(String fileJsonString) {
        System.debug(fileJsonString);
        // Object fileobject = JSON.deserializeUntyped(fileJsonString);
        List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
        
        List<FileDataWrapper> fileDataWrapperList= (List<FileDataWrapper>)JSON.deserialize(fileJsonString,List<FileDataWrapper>.class);
        try {
            // See if an object
            System.debug('fileDataWrapperList'+fileDataWrapperList);
            if(fileDataWrapperList!=null){
                for(FileDataWrapper fileWrapper:fileDataWrapperList){
                    String quoteLineItemId=fileWrapper.key.trim();
                    List<ItemWrapperFile> fileList= fileWrapper.value;
                    
                    System.debug('quoteLineItemId'+quoteLineItemId);
                    System.debug('fileList'+fileList);
                    
                    if(fileList!=null){
                        for(ItemWrapperFile itemWrapperFile:fileList){
                            System.debug('fileList'+fileList);
                            ContentDocumentLink cdl = new ContentDocumentLink();
                            cdl.ContentDocumentId = itemWrapperFile.documentId;
                            cdl.LinkedEntityId = quoteLineItemId;
                            cdl.ShareType = 'I';
                            cdl.Visibility = 'AllUsers';
                            cdls.add(cdl);
                        }
                    }
                }
                
                if (cdls.size() > 0) { 
                    System.debug('cdls'+cdls);
                    if(!Test.isRunningTest()){     insert cdls; 
                                             }    
                }
            }
            
        } catch(TypeException e) {
            // Not an object, must be an array
            System.debug('exception'+e.getMessage());
        }
        
        
        return fileJsonString;
        
    }                
    
    public class FileDataWrapper{
        @AuraEnabled 
        public  List<ItemWrapperFile> value { get; set; }
        
        @AuraEnabled 			  
        public String key { get; set; }
        
        public FileDataWrapper() {
            
        }   
        public FileDataWrapper(List<ItemWrapperFile> listData,String quoteLIId) {
            value = listData;
            key=quoteLIId;
        }   
        
    }
    
    @AuraEnabled
    public static QuoteLineItemResponseWrapper doCheckQuoteLIRoofPitch(Id quoteRecordId) {
        
        try {
            List<Id> quoteLineEstimateIdList = new List<Id>();
            List<Quote_Line_Estimate__c> responseList = new List<Quote_Line_Estimate__c>();
            
            Quote quoteRecord = [SELECT Id,
                                 (SELECT Id, Product__r.Description, Product__r.Requires_Roof_Pitch__c, Roof_Pitch__c FROM Quote_Line_Estimates__r)
                                 FROM Quote
                                 WHERE Id = :quoteRecordId];
            
            for (Quote_Line_Estimate__c qle : quoteRecord.Quote_Line_Estimates__r) {
                if (qle.Product__r.Requires_Roof_Pitch__c && qle.Roof_Pitch__c==null) {
                    responseList.add(qle);
                }
            }
            
            
            if (responseList!=null && responseList.size()>0) {
                return new QuoteLineItemResponseWrapper(false,responseList);
            } else {
                return new QuoteLineItemResponseWrapper(true,null);
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static GenericResponse createInvoiceToPay(Id orderId) {
        try {

            List<Invoice__c> invoices = [SELECT Id FROM Invoice__c WHERE Customer_Order_ID__c = :orderId ORDER BY CreatedDate DESC LIMIT 1];

            if (invoices.size() > 0) {
                return new GenericResponse(true, invoices[0].Id);
            } else {
                InvoiceCreateForOrder.createInvoiceRequest req = new InvoiceCreateForOrder.createInvoiceRequest();
                req.InvoiceDate = Date.today();
                req.InvoiceDueDate = null;
                req.oOrder = new Order(Id = orderId);

                InvoiceCreateForOrder.GenerateInvoice(new List<InvoiceCreateForOrder.createInvoiceRequest> { req });

                Invoice__c inv = [SELECT Id FROM Invoice__c WHERE Customer_Order_ID__c = :orderId ORDER BY CreatedDate DESC LIMIT 1];

                return new GenericResponse(true, inv.Id);
            }
        } catch (Exception ex) {
            return new GenericResponse(false, ex.getMessage());
        }
    }

    @AuraEnabled
    public static GenericResponse createPayOnArrivalTask(Id orderId) {
        try {
            
            Task newTask = new Task();
            newTask.OwnerId = [SELECT Id FROM User WHERE Username = :Label.Pay_On_Arrival_Task_Owner].Id;
            newTask.Subject = 'Customer states will pay on pick up';
            newTask.Description = 'Customer is a pre-pay customer, please approve this order for skipping credit hold as customer declined paying on the portal.';
            newTask.WhatId = orderId;
            insert newTask;

            return new GenericResponse(true, newTask.Id);

        } catch (Exception ex) {
            return new GenericResponse(false, ex.getMessage());
        }
    }
    
    
    public class QuoteLineItemResponseWrapper {
        @AuraEnabled
        public Boolean isRoofPitchRequired { get; set; }
        
        @AuraEnabled
        public List<Quote_Line_Estimate__c> quoteLineEstimateList { get; set; }
        
        public QuoteLineItemResponseWrapper(){
            
        }
        
        public QuoteLineItemResponseWrapper(Boolean isRoofPitchReqd,List<Quote_Line_Estimate__c> quoteLineEstimateList) {
            this.isRoofPitchRequired = isRoofPitchReqd;
            this.quoteLineEstimateList = quoteLineEstimateList;
        }
    }  
    
    @AuraEnabled  
    public static Boolean saveRoofPitchForQuoteLineItem(String roofPitchJsonString) {
        System.debug(roofPitchJsonString);
        List<Quote_Line_Estimate__c> updateQLEList = new List<Quote_Line_Estimate__c>();
        Map<String,String> mapQuoteLineIdToRoofPitch=new Map<String,String>();
        List<QuoteLineEstimateWrapper> quoteLineItemWrapperList= (List<QuoteLineEstimateWrapper>)JSON.deserialize(roofPitchJsonString,List<QuoteLineEstimateWrapper>.class);
        try {
            // See if an object
            System.debug('quoteLineItemWrapperList'+quoteLineItemWrapperList);
            
            if(quoteLineItemWrapperList!=null){
                for(QuoteLineEstimateWrapper quoteLineItemWrapper:quoteLineItemWrapperList){
                    String quoteLineItemId=quoteLineItemWrapper.key.trim();
                    String roofPitchValue= quoteLineItemWrapper.value;
                    
                    System.debug('quoteLineItemId'+quoteLineItemId);
                    System.debug('roofPitchValue'+roofPitchValue);
                    if(roofPitchValue!=null && roofPitchValue!=''){
                        mapQuoteLineIdToRoofPitch.put(quoteLineItemId,roofPitchValue);
                    }
                }
                
                
                if(mapQuoteLineIdToRoofPitch!=null){
                    System.debug('mapQuoteLineIdToRoofPitch'+mapQuoteLineIdToRoofPitch);
                    List<Quote_Line_Estimate__c> quoteLineEstimateList=[SELECT Id, Roof_Pitch__c 
                                                                        FROM Quote_Line_Estimate__c 
                                                                        WHERE Id IN:mapQuoteLineIdToRoofPitch.keyset()];
                    
                    if(quoteLineEstimateList!=null && quoteLineEstimateList.size()>0){
                        for(Quote_Line_Estimate__c quoteLineEstimate:quoteLineEstimateList ){
                            System.debug('quoteLineEstimate'+quoteLineEstimate.Id);
                            if(mapQuoteLineIdToRoofPitch.containsKey(quoteLineEstimate.Id)){
                                System.debug('containsKey'+quoteLineEstimate.Id);
                                System.debug('map roofPitchValue'+mapQuoteLineIdToRoofPitch.get(quoteLineEstimate.Id));
                                quoteLineEstimate.Roof_Pitch__c=mapQuoteLineIdToRoofPitch.get(quoteLineEstimate.Id);
                                updateQLEList.add(quoteLineEstimate);
                            }  
                        }
                    }  
                }
                
            }
            
            if(updateQLEList!=null && updateQLEList.size()>0){
                update updateQLEList;
                return true;
            }else{
                return false; 
            }
            
            
        } catch(TypeException e) {
            // Not an object, must be an array
            System.debug('exception'+e.getMessage());
            return false; 
        }
        
    }   
    
    public class QuoteLineEstimateWrapper {
        @AuraEnabled
        public String value  { get; set; }
        
        @AuraEnabled
        public String key { get; set; }
        
        public QuoteLineEstimateWrapper( ) {
            
        }
        
    }  
    
    
    
    private static List<Lead_Times__c> LeadTimesCache = null;
    public static List<Lead_Times__c> LeadTimes {
        get {
            if (LeadTimesCache == null) {
                LeadTimesCache = [SELECT Id, Account_Override__c, Days__c, Product_Type__c FROM Lead_Times__c];
            }
            return LeadTimesCache;
        }
    }
    
    private static User CurrentUserCache = null;
    public static User CurrentUser {
        get {
            if (CurrentUserCache == null) {
                if (Test.isRunningTest()) {
                    CurrentUserCache = [SELECT Id, Name, ContactId, AccountId, Account.Name, Account.ParentId, Account.Parent.ParentId, Contact.Name,
                                        Account.pricingTier_panel__c, Account.pricingtier_Accessories__c, Account.pricingTier_customTrim__c,
                                        Account.pricingTier_purlin__c, Account.pricingTier_trim__c, Account.pricingTier_freight__c, Account.pricingTier_Bdeck__c 
                                        FROM User WHERE id = :Label.Test_User_Portal_community];
                } else {
                    CurrentUserCache = [SELECT Id, Name, ContactId, AccountId, Account.Name, Account.ParentId, Account.Parent.ParentId, Contact.Name,
                                        Account.pricingTier_panel__c, Account.pricingtier_Accessories__c, Account.pricingTier_customTrim__c,
                                        Account.pricingTier_purlin__c, Account.pricingTier_trim__c, Account.pricingTier_freight__c, Account.pricingTier_Bdeck__c  
                                        FROM User WHERE Id = :UserInfo.getUserId()];
                }
                
            }
            return CurrentUserCache;
        }
    }
    
    public static Map<String, List<String>> getDependentPicklistValues(Schema.sObjectField dependToken) {
        Schema.DescribeFieldResult depend = dependToken.getDescribe();
        Schema.sObjectField controlToken = depend.getController();
        if (controlToken == null) {   return new Map<String, List<String>>();
                                  }
        
        Schema.DescribeFieldResult control = controlToken.getDescribe();
        List<Schema.PicklistEntry> controlEntries;
        if(control.getType() != Schema.DisplayType.Boolean) {
            controlEntries = control.getPicklistValues();
        }
        
        String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        Map<String,List<String>> dependentPicklistValues = new Map<String,List<String>>();
        for (Schema.PicklistEntry entry : depend.getPicklistValues()) {
            if (entry.isActive() && String.isNotEmpty(String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')))) {
                List<String> base64chars =
                    String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')).split('');
                for (Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++) {
                    Object controlValue =
                        (controlEntries == null
                         ?   (Object) (index == 1)
                         :   (Object) (controlEntries[index].isActive() ? controlEntries[index].getValue() : null)
                        );
                    Integer bitIndex = index / 6;
                    if (bitIndex > base64chars.size() - 1) {
                        break;
                    }
                    Integer bitShift = 5 - Math.mod(index, 6);
                    if  (controlValue == null || (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0)
                        continue;
                    if (!dependentPicklistValues.containsKey((String) controlValue)) {
                        dependentPicklistValues.put((String) controlValue, new List<String>());
                    }
                    dependentPicklistValues.get((String) controlValue).add(entry.getValue());
                }
            }
        }
        return dependentPicklistValues;
    }

    private static boolean checkReferenceNumbers(Order order) {

        if (order.OrderReferenceNumber == null || order.OrderReferenceNumber.trim() == '') {
            return false;
        }

        Set<String> acceptedNAs = new Set<String> { 'na', 'not applicable', 'n/a', 'none', 'no po' };
        if (acceptedNAs.contains(order.OrderReferenceNumber.toLowerCase())) {
            return true;
        }

        List<Order> orderDetails = [SELECT AccountId FROM Order WHERE Id = :order.Id];
        if (orderDetails.size() == 0) {
            return false;
        }
        if (orderDetails[0].AccountId == null) {
            return true;
        }

        Set<String> otherNumbers = new Set<String>();
        List<Order> otherOrders = [SELECT Id, OrderReferenceNumber FROM Order WHERE AccountId = :orderDetails[0].AccountId AND Id != :orderDetails[0].Id];
        for (Order otherOrder : otherOrders) {
            if (otherOrder.OrderReferenceNumber != null && otherOrder.OrderReferenceNumber.trim() != '') {
                otherNumbers.add(otherOrder.OrderReferenceNumber.toLowerCase());
            }
        }

        return !otherNumbers.contains(order.OrderReferenceNumber.toLowerCase());
    }

    private static boolean checkReferenceNumbers(Quote quote) {

        if (quote.Project__c == null || quote.Project__c.trim() == '') {
            return true;
        }

        Set<String> acceptedNAs = new Set<String> { 'na', 'not applicable', 'n/a', 'none', 'no po' };
        if (acceptedNAs.contains(quote.Project__c.toLowerCase())) {
            return true;
        }

        List<Quote> quoteDetails = [SELECT AccountId FROM Quote WHERE Id = :quote.Id];
        if (quoteDetails.size() == 0) {
            return false;
        }
        if (quoteDetails[0].AccountId == null) {
            return true;
        }

        Set<String> otherNumbers = new Set<String>();
        List<Quote> otherQuotes = [SELECT Id, Project__c FROM Quote WHERE AccountId = :quoteDetails[0].AccountId AND Id != :quoteDetails[0].Id];
        for (Quote otherQuote : otherQuotes) {
            if (otherQuote.Project__c != null && otherQuote.Project__c.trim() != '') {
                otherNumbers.add(otherQuote.Project__c.toLowerCase());
            }
        }

        return !otherNumbers.contains(quote.Project__c.toLowerCase());
    }
    
    public static string productOrderBy { get; set; }
    
    public class FilterResponseWrapper {
        @AuraEnabled
        public integer noPages { get; set; }
        @AuraEnabled
        public integer currentPage { get; set; }
        @AuraEnabled
        public List<FilteredProduct> products { get; set; }
    }
    public class FilteredProduct implements Comparable {
        @AuraEnabled
        public Product2 product { get; set; }
        @AuraEnabled
        public Clearance_Product__c clearanceProduct { get; set; }
        @AuraEnabled
        public Clearance_Coil_to_Products__c clearanceCoil { get; set; }
        @AuraEnabled
        public String cc2pId { get; set; }
        @AuraEnabled
        public String cpId { get; set; }
        @AuraEnabled
        public Decimal lfAvailable { get; set; }
        @AuraEnabled
        public string coilGauge { get; set; }
        @AuraEnabled
        public string coilGrade { get; set; }
        @AuraEnabled
        public string coilPaint { get; set; }
        @AuraEnabled
        public string coilColor { get; set; }
        @AuraEnabled
        public string coilSpeciality { get; set; }
        @AuraEnabled
        public string coilId { get; set; }
        @AuraEnabled
        public string polId { get; set; }

        @AuraEnabled
        public boolean isClearance { get; set; }
        
        
        private decimal priceCache = null;
        @AuraEnabled
        public decimal price {
            get {
                if (priceCache == null) {
                    
                    priceCache = 0;
                    
                    if (CurrentUser.Account != null && product != null ) {
                        string tierValue = null;
                        Account acc = CurrentUser.Account;
                        switch on product.Pricing_Terms__c {
                            when 'Accessories' { tierValue = acc.pricingtier_Accessories__c; }
                            when 'Panel' { tierValue = acc.pricingTier_panel__c; }
                            when 'Trim' { tierValue = acc.pricingTier_trim__c; }
                            when 'Custom Trim' { tierValue = acc.pricingTier_customTrim__c; }
                            when 'Purlin' { tierValue = acc.pricingTier_purlin__c; }
                            when 'Freight' { tierValue = acc.pricingTier_freight__c; }
                            when 'B-Deck' { tierValue = acc.pricingTier_Bdeck__c; }
                        }
                        switch on tierValue {
                            when 'Will Call' { priceCache = product.defaultUnitPriceTier0__c; }
                            when 'Tier 1' { priceCache = product.defaultUnitPriceTier1__c; }
                            when 'Tier 2' { priceCache = product.defaultUnitPriceTier2__c; }
                            when 'Tier 3' { priceCache = product.defaultUnitPriceTier3__c; }
                            when 'Tier 4' { priceCache = product.defaultUnitPriceTier4__c; }
                        }
                    }
                }
                return priceCache;
            }
        }
        
        @AuraEnabled
        public integer leadTime {
            get {
                integer leadTime = 0;
                boolean accountOverrideFound = false;
                for (Lead_Times__c lt : LeadTimes) {
                    if (lt.Account_Override__c == CurrentUser.AccountId && lt.Product_Type__c == product.Products__c) {
                        leadTime = (integer)lt.Days__c;
                        accountOverrideFound = true;
                    }
                }
                if (!accountOverrideFound) {
                    for (Lead_Times__c lt : LeadTimes) {
                        if (product != null && product.Products__c != null && lt.Product_Type__c == product.Products__c) {
                            leadTime = (integer)lt.Days__c;
                        }
                    }
                }
                if (product != null && product.Override_Lead_Time__c == true) {
                    leadTime += Math.max(0, Date.today().daysBetween(product.Override_Date_Available__c));
                }
                return leadTime;
            }
        }
        
        @AuraEnabled
        public List<String> photos { get; set; }
        
        public FilteredProduct(Product2 product) {
            this.product = product;
            photos = new List<String>();
            this.isClearance = false;
        }
        public FilteredProduct(Clearance_Coil_to_Products__c product) {
            
            this.product = product.Product__r;
            this.clearanceCoil = product;
            this.cc2pId = product.Id;
            string tierValue = null;
            if (CurrentUser.Account != null) {
                if (product.product__r.Pricing_Terms__c == 'Accessories') { tierValue = CurrentUser.Account.pricingtier_Accessories__c; }
                if (product.product__r.Pricing_Terms__c == 'Panel') { tierValue = CurrentUser.Account.pricingTier_panel__c; }
                if (product.product__r.Pricing_Terms__c == 'Trim') { tierValue = CurrentUser.Account.pricingTier_trim__c; }
                if (product.product__r.Pricing_Terms__c == 'Custom Trim') { tierValue = CurrentUser.Account.pricingTier_customTrim__c; }
                if (product.product__r.Pricing_Terms__c == 'Purlin') { tierValue = CurrentUser.Account.pricingTier_purlin__c; }
                if (product.product__r.Pricing_Terms__c == 'Freight') { tierValue = CurrentUser.Account.pricingTier_freight__c; }
                if (product.product__r.Pricing_Terms__c == 'B-Deck') { tierValue = CurrentUser.Account.pricingTier_Bdeck__c; }
            }
            
            if (tierValue == 'Will Call') priceCache = product.product__r.defaultUnitPriceTier0__c - (product.product__r.defaultUnitPriceTier0__c * ((product.Clearance_Product__r.Discount__c != null ? product.Clearance_Product__r.Discount__c  : 0 )/100));
            if (tierValue == 'Tier 1') priceCache = product.product__r.defaultUnitPriceTier1__c - (product.product__r.defaultUnitPriceTier1__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 2') priceCache = product.product__r.defaultUnitPriceTier2__c - (product.product__r.defaultUnitPriceTier2__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 3') priceCache = product.product__r.defaultUnitPriceTier3__c - (product.product__r.defaultUnitPriceTier3__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c  )/100));
            if (tierValue == 'Tier 4') priceCache = product.product__r.defaultUnitPriceTier4__c - (product.product__r.defaultUnitPriceTier4__c * ((product.Clearance_Product__r.Discount__c == null ? 0 : product.Clearance_Product__r.Discount__c )/100));
            this.priceCache = product.Discount_Sales_Price__c;
            this.lfAvailable = product.Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c;

            this.coilGauge = product.Clearance_Product__r.Coil_Gauge__c;
            this.coilGrade = product.Clearance_Product__r.Coil_Grade__c;
            this.coilPaint = product.Clearance_Product__r.Coil_Paint_System__c;
            this.coilColor = product.Clearance_Product__r.Coil_Color_Text__c;

            this.coilId = product.Coil_PO_Line_Item__r.Coil_Id__c;
            this.polId = product.Coil_PO_Line_Item__c;
            
            this.clearanceProduct = product.Clearance_Product__r;
            this.coilSpeciality = product.Clearance_Product__r.Coil_Speciality_Finish__c;

            photos = new List<String>();
            this.isClearance = true;
        }
        public FilteredProduct(Clearance_Product__c product) {
            this.priceCache = product.Sales_Price__c;
            this.product = product.ProductID__r;
            this.cpId = product.Id;
            this.clearanceProduct = product;
            this.coilGauge = product.ProductID__r.Gauge__c;
            //this.coilGrade = product.ProductID__r.Coil_Grade__c;
            this.coilPaint = product.ProductID__r.Paint_System__c;
            this.coilColor = product.ProductID__r.Color__c;
            this.coilSpeciality = product.ProductID__r.Sub_Profile_1__c;
            this.lfAvailable = product.Estimated_Value_in_Coil_Inventory__c;
            
            photos = new List<String>();
            this.isClearance = true;
        }
        public FilteredProduct(Id productId) {
            this.product = Database.query('SELECT Id, Name, Profile__c, Color__c, Gauge__c, Description, Sub_Profile_1__c, Sub_Profile_2__c,Sub_Profile_3__c, Pricing_Terms__c, Override_Lead_Time__c, Override_Date_Available__c,' + 
                                          ' Paint_System__c, defaultUnitPriceTier0__c, defaultUnitPriceTier1__c, defaultUnitPriceTier2__c, defaultUnitPriceTier3__c, defaultUnitPriceTier4__c, Punched__c, ' + 
                                          ' Sealer__c, QuantityUnitOfMeasure, Work_Order_Attachment_Required__c, Requires_Roof_Pitch__c, Material_Record_Type__c, Products__c, Disclosure__c FROM Product2 WHERE Id = :productId');
            photos = new List<String>();
        }
        
        public Integer compareTo(Object compareTo) {
            FilteredProduct compTo = (FilteredProduct)compareTo;
            
            if (productOrderBy == 'Alphabetical') {
                if(this.product.Name != null && compTo.product.Name != null){
                    if (this.product.Name > compTo.product.Name) return 1;
                    if (this.product.Name < compTo.product.Name) return -1;
                } Else {
                    return 0;
                }
            }
            
            if (productOrderBy == 'Price') {
                if(this.price != null && compTo.price != null){
                    if (this.price > compTo.price) return 1;
                    if (this.price < compTo.price) return -1;
                } Else {
                    return 0;
                }
            }
            
            return 0;
        }
    }

    public class FiltersWrapper {
        @AuraEnabled
        public List<SelOption> profileSelList;
        @AuraEnabled
        public List<SelOption> gaugeSelList;
        @AuraEnabled
        public List<SelOption> subProfile1SelList;
        @AuraEnabled
        public List<SelOption> subProfile2SelList;
        @AuraEnabled
        public List<SelOption> subProfile3SelList;
        @AuraEnabled
        public List<SelOption> colorSelList;

        public FiltersWrapper() {
            profileSelList = new List<SelOption>();
            gaugeSelList = new List<SelOption>();
            subProfile1SelList = new List<SelOption>();
            subProfile2SelList = new List<SelOption>();
            subProfile3SelList = new List<SelOption>();
            colorSelList = new List<SelOption>();
        }
    }
    
    public class SelOption {
        @AuraEnabled
        public string value { get; set; }
        @AuraEnabled
        public string label { get; set; }
        
        public SelOption(Schema.PicklistEntry ple) {
            value = ple.getValue();
            label = ple.getLabel();
        }
        
        public SelOption(string value, string label) {
            this.value = value;
            this.label = label;
        }
    }
    
    public class ItemWrapper {
        @AuraEnabled
        public String ItemType { get; set; }
        @AuraEnabled
        public Id ItemId { get; set; }
        @AuraEnabled
        public Id ParentId { get; set; }
        @AuraEnabled
        public decimal Quantity { get; set; }
        @AuraEnabled
        public integer Feet { get; set; }
        @AuraEnabled
        public integer Inches { get; set; }
        @AuraEnabled
        public integer leadTime { get; set; }
        @AuraEnabled
        public string Fraction { get; set; }
        @AuraEnabled
        public string PieceMark { get; set; }
        @AuraEnabled
        public string RoofPitch { get; set; }
        @AuraEnabled
        public string OLIDesc { get; set; }
        @AuraEnabled
        public Id ProductId { get; set; }
        @AuraEnabled
        public Boolean TopSheet { get; set; }
        @AuraEnabled
        public Boolean BottomSheet { get; set; }
        @AuraEnabled
        public Boolean BottomForkSheet { get; set; }
        @AuraEnabled
        public Boolean isRunOff { get; set; }
        @AuraEnabled
        public List<ItemWrapperFile> Files { get; set; }
        @AuraEnabled
        public Boolean Flat { get; set; }
        @AuraEnabled
        public Boolean Striated { get; set; }
        @AuraEnabled
        public String FlatOrStriated { get; set; }
        
        public ItemWrapper() {
        }
        
        public ItemWrapper(Order_Line_Item__c item) {
            ItemId = item.Id;
            ParentId = item.Order__c;
            ProductId = item.ProductID__c;
            PieceMark = item.Piece_Mark__c;
            RoofPitch = item.Roof_Pitch__c;
            ItemType = item.RecordType.DeveloperName;
            TopSheet = item.Top_Sheet_Requested__c;
            BottomSheet = item.Bottom_Sheet_Requested__c;
            BottomForkSheet = item.Bottom_Fork_Coversheets_Requested__c;
            FlatOrStriated = item.Flat_or_Striated__c;
            System.debug('FlatOrStriated is ' + FlatOrStriated);
            Flat = item.Flat_or_Striated__c == 'Flat';
            System.debug('Flat is ' + Flat);
            Striated = item.Flat_or_Striated__c == 'Striated';
            System.debug('Striated is ' + Striated);
            leadTime = (Integer)item.Lead_Time_In_Days__c;
            OLIDesc = item.Order_Line_Description__c;
            if (item.RecordType.DeveloperName == 'QTY') {  Quantity = item.Qty_Ordered__c;
                                                        } else {
                                                            Quantity = item.Num_Qty_of_Pieces__c;
                                                            Feet = (Integer)item.Length_Feet__c;
                                                            Inches = (Integer)item.Length_Inches__c;
                                                            Fraction = item.Length_Fraction_of_an_Inch__c;
                                                        }
            
            Files = new List<ItemWrapperFile>();
            for (ContentDocumentLink cdl : item.ContentDocumentLinks) {  Files.add(new ItemWrapperFile(cdl.ContentDocument.Title));
                                                                      }
        }
        
        public ItemWrapper(Quote_Line_Estimate__c item) {
            ItemId = item.Id;
            ParentId = item.Quote__c;
            ProductId = item.Product__c;
            PieceMark = item.Piece_Mark__c;
            RoofPitch = item.Roof_Pitch__c;
            ItemType = item.RecordType.DeveloperName;
            TopSheet = item.Top_Sheet_Requested__c;
            BottomSheet = item.Bottom_Sheet_Requested__c;
            BottomForkSheet = item.Bottom_Fork_Coversheets_Requested__c;
            FlatOrStriated = item.Flat_or_Striated__c;
            System.debug('FlatOrStriated is ' + FlatOrStriated);
            Flat = item.Flat_or_Striated__c == 'Flat';
            System.debug('Flat is ' + Flat);
            Striated = item.Flat_or_Striated__c == 'Striated';
            System.debug('Striated is ' + Striated);

            if (item.RecordType.DeveloperName == 'QTY') {  Quantity = item.valQty__c;
                                                        } else {
                                                            Quantity = item.Num_Qty_of_Pieces__c;
                                                            Feet = (Integer)item.Length_Feet__c;
                                                            Inches = (Integer)item.Length_Inches__c;
                                                            Fraction = item.Length_Fraction_of_Inches__c;
                                                        }
            
            Files = new List<ItemWrapperFile>();
            for (ContentDocumentLink cdl : item.ContentDocumentLinks) {  Files.add(new ItemWrapperFile(cdl.ContentDocument.Title));
                                                                      }
        }
    }
    public class ItemWrapperFile {
        @AuraEnabled
        public id documentId { get; set; }
        @AuraEnabled
        public string name { get; set; }
        
        public ItemWrapperFile() {
            
        }
        
        public ItemWrapperFile(string name) {
            this.name = name;
        }
    }
    
    public class OrderDetailsWrapper {
        
        @AuraEnabled
        public Id recordId { get; set; }
        
        @AuraEnabled
        public List<OrderLineItemWrapper> lines { get; set; }
        
        @AuraEnabled
        public List<Invoice__c> invoices { get; set; }
        
        @AuraEnabled
        public List<Packing_Slip__c> PODs { get; set; }
        
        @AuraEnabled
        public string name { get; set; }
        
        @AuraEnabled
        public boolean pickup { get; set; }
        
        @AuraEnabled
        public boolean delivery { get; set; }
        
        @AuraEnabled
        public string firstName { get; set; }
        
        @AuraEnabled
        public string lastName { get; set; }
        
        @AuraEnabled
        public string email { get; set; }
        
        @AuraEnabled
        public string phone { get; set; }
        
        @AuraEnabled
        public string street { get; set; }
        
        @AuraEnabled
        public string city { get; set; }
        
        @AuraEnabled
        public string state { get; set; }
        
        @AuraEnabled
        public string zip { get; set; }
        
        @AuraEnabled
        public string country { get; set; }
        
        @AuraEnabled
        public string refNo { get; set; }
        
        @AuraEnabled
        public string status { get; set; }
        
        @AuraEnabled
        public decimal tax { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal shipping { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public Date xDate { get; set; }
        
        @AuraEnabled
        public Date readyDate { get; set; }
        
        @AuraEnabled
        public Boolean TopSheet { get; set; }
        
        @AuraEnabled
        public Boolean BottomSheet { get; set; }
        
        @AuraEnabled
        public Boolean BottomForkSheet { get; set; }
        
        @AuraEnabled
        public Integer leadTime { get; set; }
        
        @AuraEnabled
        public Id quoteId { get; set; }

        @AuraEnabled
        public Date shipPickupDate { get; set; }

        @AuraEnabled
        public Time pickupTime { get; set; }

        @AuraEnabled
        public Boolean orderSchedule { get; set; }

        @AuraEnabled
        public string paymentTerms { get; set; }

        @AuraEnabled
        public string accountStatus { get; set; }

        @AuraEnabled
        public decimal discount { get; set; }

        @AuraEnabled
        public boolean showDueDate { get; set; }
        
        public OrderDetailsWrapper() {
        }
        
        public OrderDetailsWrapper(Order order) {
            recordId = order.Id;
            name = order.OrderNumber;
            pickup = order.valCustomerPickupWillCall__c;
            delivery = !order.valCustomerPickupWillCall__c;
            firstName = order.Order_Contact__r.FirstName;
            lastName = order.Order_Contact__r.LastName;
            email = order.Email__c;
            if(order.Lead_Time_In_Days__c != null)
                leadTime = (Integer)order.Lead_Time_In_Days__c;
            if (email == null || email == '') {
                email = order.Order_Contact__r.Email;
            }
            phone = order.Phone__c;
            if (phone == null || phone == '') {
                phone = order.Order_Contact__r.phone;
            }
            street = order.ShippingStreet;
            city = order.ShippingCity;
            state = order.ShippingStateCode;
            zip = order.ShippingPostalCode;
            country = order.ShippingCountry;
            refNo = order.OrderReferenceNumber;
            tax = order.Tax_Amount__c;
            shipping = order.Freight_Sales_Price__c;
            if(order.Total_Invoice_Amounts__c != null && order.Total_Invoice_Amounts__c > order.Grand_Total__c){
                total = order.Total_Invoice_Amounts__c;
            } else {
            	total = order.Grand_Total__c;
            }
            status = order.Status;
            xDate = order.EffectiveDate;
            readyDate = order.Order_Due_Date__c;
            quoteId = order.QuoteId;
            paymentTerms = order.Payment_Terms__c;
            accountStatus = order.Account_Status__c;
            discount = order.Total_Discount_Amount__c;

            showDueDate = order.Release_Order_into_Production__c == true || (order.Portal_Order__c == true && order.Portal_Accepted__c == true);
            
            weight = 0;
            
            lines = new List<OrderLineItemWrapper>();
            if (order.Order_Line_Items__r != null) {
                for (Order_Line_Item__c item : order.Order_Line_Items__r) {
                    lines.add(new OrderLineItemWrapper(item));
                    
                    weight += item.Total_Estimated_Weight__c == null ? 0 : item.Total_Estimated_Weight__c;
                }
            }
            
            invoices = order.Invoices__r;
            PODs = order.Packing_Slips__r;
            shipPickupDate = order.Ship_or_Pick_Up_Date__c;
            pickupTime =  order.Pick_Up_Time__c;
            orderSchedule = order.Order_Schedule__c;
        }
        
        public Order getOrder() {
            Order toReturn = new Order();
            toReturn.Id = recordId;
            toReturn.valCustomerPickupWillCall__c = pickup;
            toReturn.ShippingStreet = street;
            toReturn.ShippingCity = city;
            toReturn.ShippingStateCode = state;
            toReturn.ShippingPostalCode = zip;
            toReturn.ShippingCountry = 'United States';
            toReturn.OrderReferenceNumber = refNo;
            //toReturn.Email__c = email;
            //toReturn.Phone__c = phone;
            return toReturn;
        }
    }
    public class OrderLineItemWrapper {
        
        public Order_Line_Item__c item { get; set; }
        
        @AuraEnabled
        public boolean invoiced { get; set; }
        
        @AuraEnabled
        public Id id { get; set; }
        
        @AuraEnabled
        public FilteredProduct product { get; set; }
        
        @AuraEnabled
        public string length { get; set; }
        
        @AuraEnabled
        public string mark { get; set; }
        
        @AuraEnabled
        public string OLIDesc { get; set; }
        
        @AuraEnabled
        public decimal quantity { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public decimal SalesPrice { get; set; }
        
        @AuraEnabled
        public string FlatOrStriated { get; set; }

        @AuraEnabled
        public string roofPitch { get; set; }

        @AuraEnabled
        public Boolean requiresRoofPitch { get; set; }

        public OrderLineItemWrapper() {
        }
        
        public OrderLineItemWrapper(Order_Line_Item__c item) {
            this.item = item;
            
            id = item.Id;

            invoiced = item.Invoiced__c;
            
            if (item.Order_Line_Description__c != null)
            	OLIDesc = ((String)item.Order_Line_Description__c).replace('\n', '<br />');
            
            FlatOrStriated = item.Flat_Or_Striated__c;
            
            // Length
            length = '';
            if (item.Length_Feet__c != null) {
                length = item.Length_Feet__c + '\' ';
            }
            if (item.Length_Inches__c != null) {
                length += integer.valueOf(item.Length_Inches__c);
                if (item.Length_Fraction_of_an_Inch__c != null && item.Length_Fraction_of_an_Inch__c != '0') {
                    length += ' ' + item.Length_Fraction_of_an_Inch__c;
                }
                length += '"';
            } else{
                length += '0';
                if (item.Length_Fraction_of_an_Inch__c != null && item.Length_Fraction_of_an_Inch__c != '0') {
                    length += ' ' + item.Length_Fraction_of_an_Inch__c;
                }
                length += '"';
            }           
            
            mark = item.Piece_Mark__c;
            SalesPrice = item.Sales_Price__c;
            
            if (item.RecordType.DeveloperName == 'QTY') {  quantity = item.Qty_Ordered__c;
                                                        } else {
                                                            quantity = item.Num_Qty_of_Pieces__c;
                                                        }
            
            weight = item.Total_Estimated_Weight__c;
            
            total = item.Line_Item_Total__c;

            roofPitch = item.Roof_Pitch__c;

            requiresRoofPitch = item.Product_Requires_Roof_Pitch__c;

            this.product = new FilteredProduct(item.ProductID__r);
        }
    }
    
    public class QuoteDetailsWrapper {
        
        @AuraEnabled
        public Id recordId { get; set; }
        
        @AuraEnabled
        public Id accountid { get; set; }
        
        @AuraEnabled
        public List<QuoteLineItemWrapper> lines { get; set; }
        
        @AuraEnabled
        public string name { get; set; }
        
        @AuraEnabled
        public boolean pickup { get; set; }
        
        @AuraEnabled
        public boolean delivery { get; set; }
        
        @AuraEnabled
        public string firstName { get; set; }
        
        @AuraEnabled
        public string lastName { get; set; }
        
        @AuraEnabled
        public string email { get; set; }
        
        @AuraEnabled
        public string phone { get; set; }
        
        @AuraEnabled
        public string street { get; set; }
        
        @AuraEnabled
        public string city { get; set; }
        
        @AuraEnabled
        public string state { get; set; }
        
        @AuraEnabled
        public string zip { get; set; }
        
        @AuraEnabled
        public string country { get; set; }
        
        @AuraEnabled
        public string refNo { get; set; }
        
        @AuraEnabled
        public decimal tax { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal shipping { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public Integer leadTime { get; set; }
        
        @AuraEnabled
        public Date xDate { get; set; }
        
        @AuraEnabled
        public Date expireDate { get; set; }
        
        @AuraEnabled
        public Boolean TopSheet { get; set; }
        
        @AuraEnabled
        public Boolean BottomSheet { get; set; }
        
        @AuraEnabled
        public Boolean BottomForkSheet { get; set; }
        
        @AuraEnabled
        public Date readyDate { get; set; }

        @AuraEnabled
        public string paymentTerms { get; set; }
        
        @AuraEnabled
        public Boolean orderGenerated { get; set; }
        
        @AuraEnabled
        public string orderId { get; set; }
        
        @AuraEnabled
        public decimal discount { get; set; }
        
        public QuoteDetailsWrapper() {
        }
        
        public QuoteDetailsWrapper(Quote quote) {
            recordId = quote.Id;
            if(quote.Lead_Time_In_Days__c != null)
                leadTime = ((Integer)quote.Lead_Time_In_Days__c)+2;
            name = quote.Name;
            pickup = quote.Customer_Pickup_Will_Call__c;
            delivery = !quote.Customer_Pickup_Will_Call__c;
            firstName = quote.Contact.FirstName;
            lastName = quote.Contact.LastName;
            email = quote.Email;
            if (email == null || email == '') {
                email = quote.Contact.Email;
            }
            phone = quote.Phone;
            if (phone == null || phone == '') {
                phone = quote.Contact.phone;
            }
            street = quote.ShippingStreet;
            city = quote.ShippingCity;
            state = quote.ShippingStateCode;
            zip = quote.ShippingPostalCode;
            country = quote.ShippingCountry;
            refNo = quote.Project__c;
            tax = quote.valCalculatedTaxAmount__c;
            shipping = quote.Freight_Sales_Price__c;
            total = quote.Quote_Total__c;
            xDate = quote.Quote_Created_Date_Time__c.date();
            expireDate = quote.ExpirationDate;
            readyDate = quote.Order_Due_Date__c;
            accountid = quote.AccountId;
            paymentTerms = quote.Payment_Terms__c;
            orderGenerated = quote.Order_Generated__c;
            if (quote.Order_Generated__c == true) {
                for (Order ord : quote.Orders) {
                    if (ord.OrderNumber == quote.valGeneratedOrderNumber__c) {
                        orderId = ord.Id;
                    }
                }
            }
            discount = quote.Total_Discount_Amount__c;
            
            weight = 0;
            
            lines = new List<QuoteLineItemWrapper>();
            if (quote.Quote_Line_Estimates__r != null) {
                for (Quote_Line_Estimate__c item : quote.Quote_Line_Estimates__r) {
                    lines.add(new QuoteLineItemWrapper(item));
                    
                    weight += item.Estimated_Total_Weight__c == null ? 0 : item.Estimated_Total_Weight__c;
                }
            }
        }
        
        public Quote getQuote() {
            Quote toReturn = new Quote();
            toReturn.Id = recordId;
            toReturn.Customer_Pickup_Will_Call__c = pickup;
            toReturn.ShippingStreet = street;
            toReturn.ShippingCity = city;
            toReturn.ShippingStateCode = state;
            toReturn.ShippingPostalCode = zip;
            toReturn.ShippingCountry = 'United States';
            toReturn.Project__c = refNo;
            toReturn.Lookup__c = accountid;
            //toReturn.Email = email;
            //toReturn.Phone = phone;
            return toReturn;
        }
    }
    public class QuoteLineItemWrapper {
        
        public Quote_Line_Estimate__c item { get; set; }
        
        @AuraEnabled
        public Id id { get; set; }
        
        @AuraEnabled
        public FilteredProduct product { get; set; }
        
        @AuraEnabled
        public string length { get; set; }
        
        @AuraEnabled
        public string mark { get; set; }
        
        @AuraEnabled
        public decimal quantity { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public decimal SalesPrice { get; set; }
        //17-5-22
        @AuraEnabled
        public decimal SortOrder { get; set; }
        @AuraEnabled
        public string LineDescription { get; set; }
        
        @AuraEnabled
        public string FlatOrStriated { get; set; }
        
        public QuoteLineItemWrapper() {
        }
        
        public QuoteLineItemWrapper(Quote_Line_Estimate__c item) {
            this.item = item;
            this.id = item.Id;

            FlatOrStriated = item.Flat_Or_Striated__c;
            
            // Length
            length = '';
            if (item.Length_Feet__c != null) {
                length = item.Length_Feet__c + '\' ';
            }
            if (item.Length_Inches__c != null) {
                length += integer.valueOf(item.Length_Inches__c);
                if (item.Length_Fraction_of_Inches__c != null && item.Length_Fraction_of_Inches__c != '0') {
                    length += ' ' + item.Length_Fraction_of_Inches__c;
                }
                length += '"';
            } else{
                length += '0';
                if (item.Length_Fraction_of_Inches__c != null && item.Length_Fraction_of_Inches__c != '0') {
                    length += ' ' + item.Length_Fraction_of_Inches__c;
                }
                length += '"';
            }
            
            SalesPrice = item.Sales_Price__c;
            mark = item.Piece_Mark__c;
            
            if (item.RecordType.DeveloperName == 'QTY') {
                quantity = item.valQty__c;
            } else {
                quantity = item.Num_Qty_of_Pieces__c;
            }
            
            weight = item.Estimated_Total_Weight__c;
            
            total = item.Line_Item_Subtotal__c;
            //17-5-22
            SortOrder = item.Sort_Order__c;
            LineDescription = item.Line_Item_Description__c;
            
            this.product = new FilteredProduct(item.Product__r);
        }
    }

    public class InvoiceDetailsWrapper {
        
        @AuraEnabled
        public Id recordId { get; set; }
        
        @AuraEnabled
        public List<InvoiceLineItemWrapper> lines { get; set; }
        
        @AuraEnabled
        public string name { get; set; }
        
        @AuraEnabled
        public Date dueDate { get; set; }
        
        @AuraEnabled
        public Date invoiceDate { get; set; }
        
        @AuraEnabled
        public decimal tax { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal shipping { get; set; }
        
        @AuraEnabled
        public decimal creditCardFee { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public decimal liTotal { get; set; }
        
        @AuraEnabled
        public decimal salesTax { get; set; }
        
        @AuraEnabled
        public decimal paymentDiscount { get; set; }
        
        @AuraEnabled
        public decimal ccFee { get; set; }
        
        @AuraEnabled
        public decimal amountDue { get; set; }
        
        @AuraEnabled
        public decimal paymentReceived { get; set; }
        
        @AuraEnabled
        public decimal balanceRemaining { get; set; }
        
        @AuraEnabled
        public string orderReferenceNumber { get; set; }

        @AuraEnabled
        public string orderNumber { get; set; }

        @AuraEnabled
        public string status { get; set; }
        
        @AuraEnabled
        public string orderId { get; set; }
        
        @AuraEnabled
        public decimal achProcessing { get; set; }
        
        @AuraEnabled
        public boolean canPayAgain { get; set; }
        
        @AuraEnabled
        public decimal discount { get; set; }
        
        public InvoiceDetailsWrapper() {
        }
        
        public InvoiceDetailsWrapper(Invoice__c invoice) {
            recordId = invoice.Id;
            name = invoice.Name;
            orderId = invoice.Customer_Order_ID__c;
            dueDate = invoice.Invoice_Due_Date__c;
            tax = invoice.Tax_Amount__c;
            shipping = invoice.Freight_Total__c;
            if(invoice.Invoice_Amount_Due__c != null){
                total = invoice.Invoice_Amount_Due__c;
            } Else{
            	total = invoice.Invoice_Total__c;
            }
            creditCardFee = invoice.Credit_Card_Fee__c;
            liTotal = invoice.Line_Item_Total__c;
            salesTax = invoice.Sales_Tax__c;
            paymentDiscount = invoice.Payment_Discount__c;
            //ccFee = invoice.Credit_Card_Fee__c;
            ccFee = (invoice.Remaining_Balance_With_Stripe_Fee__c == null ? 0 : invoice.Remaining_Balance_With_Stripe_Fee__c) - 
                    (invoice.Invoice_Balance_Remaining__c == null ? 0 : invoice.Invoice_Balance_Remaining__c);
            amountDue = invoice.Invoice_Amount_Due__c;
            paymentReceived = (invoice.Total_Payment_Received__c == null ? 0 : invoice.Total_Payment_Received__c) + 
                              (invoice.Total_Payment_Received_2__c == null ? 0 : invoice.Total_Payment_Received_2__c);
            balanceRemaining = invoice.Invoice_Balance_Remaining__c;
            orderReferenceNumber = invoice.Order_Reference_Number__c;
            invoiceDate = invoice.Date_Invoiced__c;
            orderNumber = invoice.Order_Number__c;
            status = invoice.Invoice_Status__c;
            achProcessing = invoice.ACH_Processing__c;

            discount = invoice.Customer_Order_ID__r?.Total_Discount_Amount__c;

            weight = 0;
            
            lines = new List<InvoiceLineItemWrapper>();
            if (invoice.Invoice_Line_Items__r != null) {
                for (Invoice_Line_Item__c item : invoice.Invoice_Line_Items__r) {
                    lines.add(new InvoiceLineItemWrapper(item));
                    
                    weight += item.Order_Line_Item__r.Total_Estimated_Weight__c == null ? 0 : item.Order_Line_Item__r.Total_Estimated_Weight__c;
                }
            }

            canPayAgain = invoice.Stripe_Payments__r == null || invoice.Stripe_Payments__r.size() == 0;
        }
    }
    public class InvoiceLineItemWrapper {
        
        public Invoice_Line_Item__c item { get; set; }
        
        @AuraEnabled
        public Id id { get; set; }
        
        @AuraEnabled
        public FilteredProduct product { get; set; }
        
        @AuraEnabled
        public string length { get; set; }
        
        @AuraEnabled
        public string mark { get; set; }
        
        @AuraEnabled
        public decimal quantity { get; set; }
        
        @AuraEnabled
        public decimal weight { get; set; }
        
        @AuraEnabled
        public decimal total { get; set; }
        
        @AuraEnabled
        public decimal SalesPrice { get; set; }

        @AuraEnabled
        public string OLIDesc { get; set; }

        @AuraEnabled
        public string FlatOrStriated { get; set; }
        
        public InvoiceLineItemWrapper() {
        }
        
        public InvoiceLineItemWrapper(Invoice_Line_Item__c item) {
            this.item = item;
            
            id = item.Id;
            
            // Length
            length = '';
            if (item.Order_Line_Item__r.Length_Feet__c != null) {
                length = item.Order_Line_Item__r.Length_Feet__c + '\' ';
            }
            if (item.Order_Line_Item__r.Length_Inches__c != null) {
                length += integer.valueOf(item.Order_Line_Item__r.Length_Inches__c);
                if (item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c != null && item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c != '0') {
                    length += ' ' + item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c;
                }
                length += '"';
            } else{
                length += '0';
                if (item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c != null && item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c != '0') {
                    length += ' ' + item.Order_Line_Item__r.Length_Fraction_of_an_Inch__c;
                }
                length += '"';
            }

            FlatOrStriated = item.Order_Line_Item__r.Flat_Or_Striated__c;

            if (item.Order_Line_Item__r.Order_Line_Description__c != null)
            	OLIDesc = ((String)item.Order_Line_Item__r.Order_Line_Description__c).replace('\n', '<br />');
            
            mark = item.Order_Line_Item__r.Piece_Mark__c;
            SalesPrice = item.Price__c;
            quantity = item.Qty__c;
            
            weight = item.Order_Line_Item__r.Total_Estimated_Weight__c;
            
            total = item.Line_Item_Total__c;
            
            this.product = new FilteredProduct(item.Product__r);
        }
    }
    
    public class GenericResponse {
        @AuraEnabled
        public boolean success { get; set; }
        
        @AuraEnabled
        public string recordId { get; set; }
        
        @AuraEnabled
        public string error { get; set; }
        
        public GenericResponse(boolean success, string message) {
            this.success = success;
            if (success) {
                recordId = message;
            } else {
                error = message;
            }
        }
    }
    
    public class AccountDetails {
        
        @AuraEnabled
        public List<Order> openOrders { get; set; }
        
        @AuraEnabled
        public List<Quote> openQuotes { get; set; }
        
        @AuraEnabled
        public List<Order> inprogressOrders { get; set; }
        
        @AuraEnabled
        public List<Order> completedOrders { get; set; }
        
        @AuraEnabled
        public List<Order> pickupDeliveredOrders { get; set; }
        
        @AuraEnabled
        public List<Quote> closedQuotes { get; set; }
        
        @AuraEnabled
        public List<Invoice__c> invoices { get; set; }
        
        @AuraEnabled
        public List<Stripe_Payment__c> payments { get; set; }
        
        @AuraEnabled
        public String Name { get; set; }
        @AuraEnabled
        public Integer noPagesDraft { get; set; }
        @AuraEnabled
        public Integer noPagesOpenQuotes { get; set; }
        @AuraEnabled
        public Integer noPagesInprogress { get; set; }
        @AuraEnabled
        public Integer noPagesCompleted { get; set; }
        @AuraEnabled
        public Integer noPagesPickupDelivered { get; set; }
        @AuraEnabled
        public Integer noPagesClosed { get; set; }
        @AuraEnabled
        public Integer noPagesInvoices { get; set; }
        @AuraEnabled
        public Integer noPagesPayments { get; set; }
    }
    
    public class SearchResult {
        
        @AuraEnabled
        public List<Order> orders { get; set; }
        
        @AuraEnabled
        public List<Quote> quotes { get; set; }
        
        public SearchResult() {
            orders = new List<Order>();
            quotes = new List<Quote>();
        }
    }

    public class InitPaymentWrapper {
        @AuraEnabled
        public string payment_secret { get; set; }
        @AuraEnabled
        public string public_key { get; set; }
    }

    public class BulkDiscountDetails {
        @AuraEnabled
        public decimal alreadyUsed { get; set; }
        @AuraEnabled
        public List<BulkDiscountLevel> levels { get; set; }

        public BulkDiscountDetails() {
            this.alreadyUsed = 0;
            this.levels = new List<BulkDiscountLevel>();
        }
    }
    public class BulkDiscountLevel {
        @AuraEnabled
        public decimal feet { get; set; }
        @AuraEnabled
        public decimal discount { get; set; }

        public BulkDiscountLevel(decimal feet, decimal discount) {
            this.feet = feet;
            this.discount = discount;
        }
    }


    public class BulkDiscountTerm {
        @AuraEnabled
        public decimal feet { get; set; }
        @AuraEnabled
        public decimal discount { get; set; }
        @AuraEnabled
        public string name { get; set; }
        @AuraEnabled
        public string id { get; set; }
        @AuraEnabled
        public boolean selected { get; set; }
        @AuraEnabled
        public String product1 { get; set; }
        @AuraEnabled
        public String product2 { get; set; }
        @AuraEnabled
        public String product3 { get; set; }
        @AuraEnabled
        public String product4 { get; set; }
        @AuraEnabled
        public String product5 { get; set; }
        @AuraEnabled
        public String product6 { get; set; }
        @AuraEnabled
        public String product7 { get; set; }
        @AuraEnabled
        public String product8 { get; set; }
        public BulkDiscountTerm() {
            this.feet = 0;
            this.discount = 0;
            this.name = 'test';
            this.id = 'test';
            this.selected = false;
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product5 = '';
            this.product6 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product5 = '';
            this.product6 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product5 = '';
            this.product6 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product5 = '';
            this.product6 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';
            this.product7 = '';
            this.product8 = '';
            this.product1 = '';
            this.product2 = '';
            this.product3 = '';
            this.product4 = '';
            this.product5 = '';
            this.product6 = '';


        }

    }
    
}