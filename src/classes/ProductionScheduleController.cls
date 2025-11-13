public without sharing class ProductionScheduleController {
    static final String OPERATOR_ROLE_NAME = 'Operator';
    public static String TYPE_OF_DAY = '';

    @AuraEnabled
    public static Boolean checkOperatorRole(){
        User currentUser = getUserById(UserInfo.getUserId());
        return OPERATOR_ROLE_NAME == currentUser.UserRole.Name;
    }



    @AuraEnabled
    public static String getOperatorByCredentials(String userName, String pass) {
        String result = '';
        List<Operator__c> currentOperator = getOperatorDataByUserName(userName);
        if(!currentOperator.isEmpty()) {
            if(currentOperator[0].Password__c == pass) result = currentOperator[0].Id;
        }
        return result;
    }

    @AuraEnabled
    public static String validateCoil(String coilId) {
        String result = '';
        List<Coil_Usage__c> coil = [
            SELECT Id, IsScanned__c, Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Coil_ID__r.Total_Linear_Ft_used__c
            FROM Coil_Usage__c
            WHERE Id = :coilId
        ];
        if(!coil.isEmpty()) {
            coil[0].IsScanned__c = true;
            update coil;
            result = 'success';
        }
        return result;
    }

    @AuraEnabled
    public static String checkCoilAvailabilityToReplace(String newCoilName, String woId, String coilName) {
        String result = 'success';
        if(newCoilName == null || newCoilName == '') { return 'New Coil Name is required'; }

        newCoilName = newCoilName.trim();
        List<WorkOrder__c> workOrder = [SELECT Id, Needed_Coil_Name__c, Net_Qty_Remaining__c FROM WorkOrder__c WHERE Id = :woId LIMIT 1];
        if(workOrder.isEmpty()){ return 'WorkOrder not found'; }

        // Check that the coil they are asking to use matches the ‘Coil to be used’ in the Work Order
        String neededCoilName = workOrder[0].Needed_Coil_Name__c;
        if(neededCoilName == null) { return 'WorkOrder does not have a Coil Name to be Used'; }
        List<Coil_Inventory__c> newCoils = [
            SELECT Id, Total_Linear_Ft_Remaining__c, Total_Linear_Ft_used__c, Coil_Used_Completely__c, Estimated_Cost_per_LF__c
            FROM Coil_Inventory__c
            WHERE Name = :newCoilName AND Material_Name__c = :neededCoilName LIMIT 1
        ];
        if(newCoils.isEmpty()) { return 'New Coil does not match the WorkOrder Coil to be Used'; }

        //Check that the cost of the coil selected by the operator is within XX% of the coil assigned by the system (if less than original coil)
        Decimal newCoilCost = newCoils[0].Estimated_Cost_per_LF__c;
        Decimal percentage = Decimal.valueOf(Label.Replacement_Coil_Cost_Percentage_Comparison);
        Coil_Inventory__c coilInv = [SELECT Estimated_Cost_per_LF__c FROM Coil_Inventory__c WHERE Name = :coilName];
        if(coilInv.Estimated_Cost_per_LF__c == null){ return 'Existing Coil Cost not found'; }
        Decimal coilCost = coilInv.Estimated_Cost_per_LF__c;
        Decimal minCost = coilCost - (coilCost * percentage/100);
        Boolean isCostInRange = (newCoilCost < coilCost && newCoilCost >= minCost) || (newCoilCost > coilCost);
        if(!isCostInRange) { return 'New Coil Cost is not within the allowed range of ' + Label.Replacement_Coil_Cost_Percentage_Comparison + '%.  Please try a different coil.'; }

        //Check that the coil is not completely used already
        if(newCoils[0].Coil_Used_Completely__c) { return 'New Coil is already completely used.  Please try a different coil.'; }

        //Check that the coil is not already assigned to the work order
        List<Coil_Usage__c> coilUsages = [SELECT Id FROM Coil_Usage__c WHERE Work_Order_No__c = :woId AND Coil_ID__c = :newCoils[0].Id];
        if(!coilUsages.isEmpty()) { return 'New Coil has already been added to this Work Order. Please try a different coil.'; }

        return result;
    }

    @AuraEnabled
    public static String checkCoilAvailabilityToAdd(String newCoilName, String woId) {
        String result = 'success';
        if(newCoilName == null || newCoilName == '') { return 'New Coil Name is required'; }

        newCoilName = newCoilName.trim();
        List<WorkOrder__c> workOrder = [SELECT Id, Needed_Coil_Name__c, Net_Qty_Remaining__c FROM WorkOrder__c WHERE Id = :woId LIMIT 1];
        if(workOrder.isEmpty()){ return 'WorkOrder not found'; }

        // Check that the coil they are asking to use matches the ‘Coil to be used’ in the Work Order
        String neededCoilName = workOrder[0].Needed_Coil_Name__c;
        if(neededCoilName == null) { return 'WorkOrder does not have a Coil Name to be Used'; }
        List<Coil_Inventory__c> newCoils = [
            SELECT Id, Total_Linear_Ft_Remaining__c, Total_Linear_Ft_used__c, Coil_Used_Completely__c, Estimated_Cost_per_LF__c
            FROM Coil_Inventory__c
            WHERE Name = :newCoilName AND Material_Name__c = :neededCoilName LIMIT 1
        ];
        if(newCoils.isEmpty()) {  return 'New Coil does not match the WorkOrder Coil to be Used.  Please try a different coil.'; }
        
        //Check that the coil is not completely used already
        if(newCoils[0].Coil_Used_Completely__c) { return 'New Coil is already completely used.  Please try a different coil.'; }

        //Check that the coil is not already assigned to the work order
        List<Coil_Usage__c> coilUsages = [SELECT Id FROM Coil_Usage__c WHERE Work_Order_No__c = :woId AND Coil_ID__c = :newCoils[0].Id];
        if(!coilUsages.isEmpty()) { return 'New Coil has already been added to this Work Order.  Please try a different coil.'; }
        
        return result;
    }

    @AuraEnabled
    public static String insertCoilUsage(String newCoilName, String woId) {
        String result = '';
        if(newCoilName == null || newCoilName == '') { return 'New Coil Name is required'; }

        newCoilName = newCoilName.trim();
        String coilId = [SELECT Id FROM Coil_Inventory__c WHERE Name = :newCoilName].Id;
        if(coilId == null){ return 'Coil not found'; }

        Coil_Usage__c coilUsage = new Coil_Usage__c(
            Work_Order_No__c = woId,
            Coil_ID__c = coilId
        );
        try{
            insert new Coil_Usage__c(Work_Order_No__c = woId, Coil_ID__c = coilId);
            result = 'success';
        } catch(Exception e) {
            result = e.getMessage();
        }
        return result;
    }

    @AuraEnabled
    public static String deleteCoilUsage(String coilName, String woId) {
        String result = '';
        List<Coil_Inventory__c> coils = [SELECT Id FROM Coil_Inventory__c WHERE Name = :coilName];
        if(coils.isEmpty()){ return 'Coil not found'; }

        List<Coil_Usage__c> coilUsage = [
            SELECT Id, IsScanned__c, Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Total_Linear_Ft_used__c, Coil_ID__r.Coil_Used_Completely__c
            FROM Coil_Usage__c
            WHERE  Coil_ID__c = :coils[0].Id AND Work_Order_No__c = :woId LIMIT 1
        ];
        if(!coilUsage.isEmpty()) {
            try{
                delete coilUsage;
                result = 'success';
            } catch(Exception e) {
                result = e.getMessage();
            }
        }
        return result;
    }


    @AuraEnabled
    public static String validateWorkOrder(
        Boolean instruction,
        Boolean machineSettings,
        Boolean instructionPart2,
        Boolean machineSettingsPart2,
        Boolean qr,
        String woId,
        Boolean is2PartWorkOrder,
        Boolean isPart1
    ) {
        System.debug('validateWorkOrder');
        String result ='';
        List<WorkOrder__c> currentOrder = getWorkOrderById(woId);
        System.debug(currentOrder);
        System.debug(currentOrder[0].Coil_Usages__r);
        if(!currentOrder.isEmpty()) {
            if(is2PartWorkOrder && !isPart1){
                currentOrder[0].IsMachineSettled_Part2__c = machineSettingsPart2;
                currentOrder[0].IsPackagingInstructions_Part2__c = instructionPart2;
            } else {
                currentOrder[0].IsMachineSettled__c = machineSettings;
                currentOrder[0].IsPackagingInstructions__c = instruction;
            }
            
            Boolean allCoilsScanned = true;
            for(Coil_Usage__c coil : currentOrder[0].Coil_Usages__r){
                if( !coil.IsScanned__c ){
                    allCoilsScanned = false;
                    break;
                }
            }
            System.debug(allCoilsScanned);
            if(allCoilsScanned){

                currentOrder[0].Status__c = 'In Progress';
                currentOrder[0].Pre_steps__c = true;
            }
            update currentOrder;
            result = 'success';
        }

        return result;
    }


    @AuraEnabled 
    public static OrderDetails getOrderDetails(String woId) {
        OrderDetails woDetails = new OrderDetails();
        List<OrderLineItem> lineItemsLst = new List<OrderLineItem>();
        List<WorkOrder__c> woLst = [
            SELECT Id, Pre_Step_Machine__c, Product_Name__r.Name, Product_Name__r.Description, Product_Name__r.Profile__c, Product_Name__r.Sub_Profile_1__c, Product_Name__r.Sub_Profile_2__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Color__c, (
                SELECT Id, Name, Order_Line_Description__c, Special_Notes__c, Total_Length_in_Inches__c
                FROM Order_Line_Items__r
            )
            FROM WorkOrder__c 
            WHERE Id = :woId
            LIMIT 1
        ];
        for(WorkOrder__c wo : woLst) {
            woDetails.productName = wo.Product_Name__r.Name == null ? '' : wo.Product_Name__r.Name;
            woDetails.description = wo.Product_Name__r.Description == null ? '' : wo.Product_Name__r.Description;
            woDetails.profile = wo.Product_Name__r.Profile__c == null ? '' : wo.Product_Name__r.Profile__c;
            woDetails.subProfile1 = wo.Product_Name__r.Sub_Profile_1__c == null ? '' : wo.Product_Name__r.Sub_Profile_1__c;
            woDetails.subProfile2 = wo.Product_Name__r.Sub_Profile_2__c == null ? '' : wo.Product_Name__r.Sub_Profile_2__c;
            woDetails.subProfile3 = wo.Product_Name__r.Sub_Profile_3__c == null ? '' : wo.Product_Name__r.Sub_Profile_3__c;
            woDetails.color = wo.Product_Name__r.Color__c == null ? '' : wo.Product_Name__r.Color__c;
            if(wo.Order_Line_Items__r.size() > 0) {
                for(Order_Line_Item__c item : wo.Order_Line_Items__r) {
                    
                    lineItemsLst.add(new OrderLineItem(
                        item.Id,
                        item.Name,
                        item.Order_Line_Description__c,
                        item.Special_Notes__c, 
                        item.Total_Length_in_Inches__c
                    ));
                }
            }
            woDetails.orderLineItems = lineItemsLst;
        }

        return woDetails;
    }
   

    
    @AuraEnabled
    public static DataResult initData(List<Id> operatorIds, String typeOfDay) {
        System.debug('initdata');
        System.debug(operatorIds);
        System.debug(typeOfDay);
        Set<Id> woIds = new Set<Id>();

        TYPE_OF_DAY = getTypeOfDayValue(typeOfDay);
        
        List<Operator__c> operatorLst = new List<Operator__c>();
        
        if(!operatorIds.isEmpty()) {
            operatorLst = getOperatorsById(operatorIds, getTypeOfDayValue(typeOfDay));
        }
        System.debug('**operatorLst');
        System.debug(operatorLst);
        if(operatorIds.isEmpty()) {
            operatorLst = getAllActiveOperators(getTypeOfDayValue(typeOfDay));
            for(Operator__c operator : operatorLst) {
                operatorIds.add(operator.Id);
            }
        }

        WorkDayLength dayLength = setupDayLengthByOvertime(operatorLst);
       
        
       
        List<Scheduling__c> scheduleLst = getRelatedScheduling(operatorIds, getTypeOfDayValue(typeOfDay));
        System.debug('**scheduleLst');
        System.debug(scheduleLst);
        if(!scheduleLst.isEmpty()) {
            for(Scheduling__c schedule : scheduleLst) {
                if(schedule.WorkOrder__c != null) woIds.add(schedule.WorkOrder__c); 
            }
        }
        List<Coil_Usage__c> coilUsages = getCoilUsageByWorkOrderId(woIds);
        Map<Id, Set<String>> operatorNames = getOperatorsNamesForScheduling(woIds);
        List<Machine__c> machinesLst = getMachineByScheduling(scheduleLst);
        System.debug('**machinesLst');
        System.debug(machinesLst);
        List<Unavailability__c> unavailabilityLst = getOperatorUnavailability(operatorIds, getTypeOfDayValue(typeOfDay));
        List<Operator> operatorWrapList = buildOperators(operatorLst, scheduleLst, unavailabilityLst, coilUsages, operatorNames);
        System.debug('**operatorWrapList');
        System.debug(operatorWrapList);
        return new DataResult(dayLength, operatorWrapList, machinesLst);
    }

    @AuraEnabled 
    public static Work_Day_Length__mdt getDayLength() {
        Work_Day_Length__mdt result = new Work_Day_Length__mdt();
        List<Work_Day_Length__mdt> dayLength = [
            SELECT End_Hours__c, End_Minutes__c, Start_Hours__c, Start_Minutes__c,
                    Day_End_Hours__c, Day_End_Minutes__c,
                    DeveloperName
            FROM Work_Day_Length__mdt 
            WHERE DeveloperName = 'Normal_Day'
        ];
        if(!dayLength.isEmpty()) result = dayLength[0];
        return result;
    }

    @AuraEnabled
    public static Scheduling__c findMaintenanceSchedule(Id currentScheduleId){
        System.debug('findMaintenanceSchedule');
        Scheduling__c currentSchedule = getSchedulingById(currentScheduleId);
        Date scheduleDate = currentSchedule.StartTime__c.date();
        Datetime startOfDay = Datetime.newInstance(scheduleDate.year(), scheduleDate.month(), scheduleDate.day(), 00, 00, 00);
        Datetime endOfDay = Datetime.newInstance(scheduleDate.year(), scheduleDate.month(), scheduleDate.day(), 12, 59, 59);

        List<Scheduling__c> maintenanceSchedule = [
            SELECT Id, Operator__c, Is_First_Step__c, WorkOrder__c, WorkOrder__r.Status__c, StartTime__c, EndTime__c, Machine__c, WorkOrder__r.Maintenance_PDF__c, WorkOrder__r.Maintenance_Order__c
            FROM Scheduling__c
            WHERE Maintenance__c = true AND Machine__c =:currentSchedule.Machine__c AND WorkOrder__r.Status__c = 'New'
            AND StartTime__c >= :startOfDay AND EndTime__c <= :endOfDay
            LIMIT 1
        ];

        if(maintenanceSchedule.size() > 0){
            return maintenanceSchedule[0];
        } else {
            return null;
        }
    }


    public static Scheduling__c getSchedulingById(String scheduleId) {
        Scheduling__c currentScheduling = new Scheduling__c();
        List<Scheduling__c> schedulingLst = [
            SELECT Id, Operator__c, WorkOrder__c, StartTime__c, EndTime__c, Machine__c, Is_First_Step__c
            FROM Scheduling__c
            WHERE Id = :scheduleId
        ];
        if(!schedulingLst.isEmpty()) currentScheduling = schedulingLst[0];
            
        return currentScheduling;

        
    }

    private static WorkDayLength setupDayLengthByOvertime(List<Operator__c> operatorLst) {
        if(!operatorLst.isEmpty()) {
            Work_Day_Length__mdt dayLengthMdt = getDayLength();
            WorkDayLength dayLength = new WorkDayLength();
            List<Overtime__c> opOvertimes = new List<Overtime__c>();
            for(Operator__c operator : operatorLst) {
                if(operator.Scheduling__r.size() != 0) {
                    for(Overtime__c overtime : operator.Overtime__r) {
                        opOvertimes.add(overtime);
                    }
                }
                
            }
            dayLength = sortOvertimesByEndTime(dayLength, opOvertimes, dayLengthMdt);
            dayLength = sortOverTimesByStartTime(dayLength, opOvertimes, dayLengthMdt);

            if(
                dayLength.endMinutes == null ||
                dayLength.endHours == null ||
                dayLength.startHours == null ||
                dayLength.startMinutes == null
            ) {
                
                //if(dayLength.endMinutes == null) dayLength.endMinutes = (Integer) dayLengthMdt.End_Minutes__c;
                //if(dayLength.endMinutes == null) dayLength.endMinutes = 59;
                if(dayLength.endMinutes == null) dayLength.endMinutes = (Integer) dayLengthMdt.Day_End_Minutes__c;
                //if(dayLength.endHours == null) dayLength.endHours = (Integer) dayLengthMdt.End_Hours__c;
                //if(dayLength.endHours == null) dayLength.endHours = 23;
                if(dayLength.endHours == null) dayLength.endHours = (Integer) dayLengthMdt.Day_End_Hours__c;

                if(dayLength.startHours == null) dayLength.startHours = (Integer) dayLengthMdt.Start_Hours__c;
                if(dayLength.startMinutes == null) dayLength.startMinutes = (Integer) dayLengthMdt.Start_Minutes__c;
            }
            
            return dayLength;
        } else {
            return null;
        }
    }

    private static WorkDayLength sortOvertimesByEndTime(WorkDayLength dayLength, List<Overtime__c> overtimeLst, Work_Day_Length__mdt dayLengthMdt) {
        if(!overtimeLst.isEmpty()) {
            Boolean isSorted = false;
            Overtime__c buf = new Overtime__c();
            while(!isSorted) {
                isSorted = true;
                for (Integer i = 0; i < overtimeLst.size()-1; i++) {
                    if(overtimeLst[i].End_Time__c > overtimeLst[i+1].End_Time__c){
                        isSorted = false;
                        buf = overtimeLst[i];
                        overtimeLst[i] = overtimeLst[i+1];
                        overtimeLst[i+1] = buf;
                    }
                }
            }

            if(overtimeLst[overtimeLst.size()-1].End_Time__c.hour() < dayLengthMdt.End_Hours__c) {
                dayLength.endHours = (Integer) dayLengthMdt.End_Hours__c;
                dayLength.endMinutes = (Integer) dayLengthMdt.End_Minutes__c;
            } else {
                dayLength.endHours = overtimeLst[overtimeLst.size()-1].End_Time__c.hour() > dayLengthMdt.End_Hours__c ? overtimeLst[overtimeLst.size()-1].End_Time__c.hour() : (Integer) dayLengthMdt.End_Hours__c;
                dayLength.endMinutes = overtimeLst[overtimeLst.size()-1].End_Time__c.minute() > dayLengthMdt.End_Minutes__c ? overtimeLst[overtimeLst.size()-1].End_Time__c.minute() : (Integer) dayLengthMdt.End_Minutes__c;
            }

        }
       

        return dayLength;
    }


    private static WorkDayLength sortOverTimesByStartTime(WorkDayLength dayLength, List<Overtime__c> overtimeLst, Work_Day_Length__mdt dayLengthMdt) {
        if(!overtimeLst.isEmpty()) {
            Boolean isSorted = false;
            Overtime__c buf = new Overtime__c();
            while(!isSorted) {
                isSorted = true;
                for (Integer i = 0; i < overtimeLst.size()-1; i++) {
                    if(overtimeLst[i].Start_Time__c > overtimeLst[i+1].Start_Time__c){
                        isSorted = false;
                        buf = overtimeLst[i];
                        overtimeLst[i] = overtimeLst[i+1];
                        overtimeLst[i+1] = buf;
                    }
                }
            }
            if(overtimeLst[0].Start_Time__c.hour() > dayLengthMdt.Start_Hours__c) {
                dayLength.startHours = (Integer) dayLengthMdt.Start_Hours__c;
                dayLength.startMinutes = (Integer) dayLengthMdt.Start_Minutes__c;
            } else {
                dayLength.startHours = overtimeLst[0].Start_Time__c.hour() < dayLengthMdt.Start_Hours__c ? overtimeLst[0].Start_Time__c.hour() : (Integer) dayLengthMdt.Start_Hours__c;
                if(overtimeLst[0].Start_Time__c.hour() != dayLengthMdt.Start_Hours__c) {
                    dayLength.startMinutes = overtimeLst[0].Start_Time__c.minute();
                } else {
                    dayLength.startMinutes = overtimeLst[0].Start_Time__c.minute() < dayLengthMdt.Start_Minutes__c ? overtimeLst[0].Start_Time__c.minute() : (Integer) dayLengthMdt.Start_Minutes__c;
                }
                
            }
            
        }
        return dayLength;
    }


    private static List<Operator> buildOperators(
        List<Operator__c> operatorLst,
        List<Scheduling__c> scheduleLst,
        List<Unavailability__c> unavailabilityLst,
        List<Coil_Usage__c> coilUsages,
        Map<Id, Set<String>> operatorNames
    ) {
        List<Operator> operators = new List<Operator>();
        for(Operator__c operator : operatorLst) {
            List<Scheduling> schedulingLst = buildSchedulingList(scheduleLst, operator, coilUsages, operatorNames);
            List<Unavailability> unavailability = buildUnavailabilityList(unavailabilityLst, operator);
            if(!schedulingLst.isEmpty()) {
                operators.add(
                    new Operator(
                        operator.Id,
                        operator.Name,
                        schedulingLst,
                        unavailability
                    )
                );
            }
            

        }
        return operators;
    }

    private static List<Scheduling> buildSchedulingList(List<Scheduling__c> scheduleLst, Operator__c operator, List<Coil_Usage__c> coilUsages, Map<Id, Set<String>> operatorNames) {
        List<Scheduling> schedulingLst = new List<Scheduling>();
        String instruction = System.Label.Packaging_Instructions;
            for(Scheduling__c schedule : scheduleLst) {
                if(schedule.Operator__c == operator.Id) {
                    schedulingLst.add( new Scheduling(
                        schedule.Id,
                        schedule.Name,
                        ''+schedule.StartTime__c.hour(),
                        ''+schedule.StartTime__c.minute(),
                        ''+schedule.EndTime__c.hour(),
                        ''+schedule.EndTime__c.minute(),
                        ''+getSchedulingTimeLength(schedule.StartTime__c, schedule.EndTime__c),
                        ''+schedule.EndTime__c.date(),
                        ''+schedule.StartTime__c.date(),
                        new Machine(schedule.Machine__c, schedule.Machine__r.Name, schedule.Machine__r.Color__c),
                        new WorkOrderWr(
                            schedule.WorkOrder__c,
                            schedule.WorkOrder__r.Name,
                            String.isBlank(schedule.WorkOrder__r.Overall_Packaging_Instructions__c) && String.isEmpty(schedule.WorkOrder__r.Overall_Packaging_Instructions__c) ? instruction : schedule.WorkOrder__r.Overall_Packaging_Instructions__c,
                            operatorNames.get(schedule.WorkOrder__c),
                            schedule.WorkOrder__r.Status__c,
                            schedule.WorkOrder__r.IsMachineSettled__c,
                            schedule.WorkOrder__r.IsPackagingInstructions__c,
                            checkScannedCoils(schedule.WorkOrder__c, coilUsages),
                            buildCoilUsages(schedule.WorkOrder__c, schedule.WorkOrder__r.Net_Qty_Remaining__c, coilUsages, scheduleLst),
                            schedule.WorkOrder__r.Maintenance_PDF__c,
                            schedule.WorkOrder__r.Maintenance_Order__c,
                            schedule.WorkOrder__r.Machine__c,
                            schedule.WorkOrder__r.Maintenance_Machine_Clear__c,
                            schedule.WorkOrder__r.Pre_Schedule_Bundle_Completed__c,
                            schedule.WorkOrder__r.Pre_Step_Machine__c,
                            schedule.WorkOrder__r.Record_Type_Dev_Name__c,
                            schedule.WorkOrder__r.Product_to_Manufacture__c,
                            schedule.WorkOrder__r.Product_to_Manufacture_Description__c,
                            schedule.WorkOrder__r.Product_to_Manufacture__r.Name,
                            schedule.WorkOrder__r.IsMachineSettled_Part2__c,
                            schedule.WorkOrder__r.IsPackagingInstructions_Part2__c
                        ),
                        schedule.IsUrgent__c,
                        schedule.Maintenance__c,
                        schedule.Is_First_Step__c
                    ));
                }
            }
        return schedulingLst;
    }

    private static List<CoilUsage> buildCoilUsages(Id woId, Decimal woQtyRemaining, List<Coil_Usage__c> coilUsages, List<Scheduling__c> scheduleLst) {

        List<CoilUsage> resultCoils = populateCoilsUsage(woId, woQtyRemaining, coilUsages, scheduleLst); 
        return resultCoils;
    }

    private static Boolean checkScannedCoils(Id woId, List<Coil_Usage__c> coilUsages) {
        Boolean isScanned = false;
        if(!coilUsages.isEmpty()) {
            Boolean isScannedTmp = true;
            for(Coil_Usage__c coil : coilUsages) {
                if(coil.Work_Order_No__c == woId) {
                    if(!coil.IsScanned__c) isScannedTmp = false;
                }
            }
            isScanned = isScannedTmp;
        }
       
        return isScanned;
    }


    private static List<CoilUsage> populateCoilsUsage(Id woId, Decimal woQtyRemaining, List<Coil_Usage__c> coils, List<Scheduling__c> scheduleLst) {
        List<CoilUsage> coilUsageLst = new List<CoilUsage>();
        if(!coils.isEmpty()) {
            for(Coil_Usage__c coil : coils) {
                if(woId == coil.Work_Order_No__c) {
                    coilUsageLst.add(new CoilUsage(
                        coil.Id,
                        coil.Coil_ID__r.Name,
                        String.valueOf(coil.Coil_ID__r.Id).substring(0,15),
                        coil.Coil_ID__r.Total_Linear_Ft_used__c > 0 ? true : false, // Disable the "Replace Coil" button on scanCoilModal if the coil is open
                        String.valueOf(coil.Coil_ID__r.Total_Linear_Ft_Remaining__c),
                        String.isBlank(coil.Coil_ID__r.Material_Description__c) ? '' : coil.Coil_ID__r.Material_Description__c,
                        coil.IsScanned__c ? true : checkPreviousWorkOrder(coil, scheduleLst, coils),
                        coil.IsBundleScanned__c,
                        woQtyRemaining,
                        woId
                    ));
                }
               
            }
        }

        return coilUsageLst;
    }

    private static Long getSchedulingTimeLength(Datetime startDate, Datetime endDate) {
        Long dt1Long = startDate.getTime();
        Long dt2Long = endDate.getTime();
        Long milliseconds = dt2Long - dt1Long;
        Long seconds = milliseconds / 1000;
        Long minutes = seconds / 60;
        
        return seconds / 60;
    }

    private static List<String> getOperatorsName(List<Scheduling__c> scheduleLst, Id woId) {
        List<String> operatorNames = new List<String>();
        for(Scheduling__c schedule : scheduleLst) {
            if(schedule.WorkOrder__c != null && schedule.WorkOrder__c == woId) {
                operatorNames.add(schedule.Operator__r.Name);
            }
        }

        return operatorNames;
    }

    private static List<Unavailability> buildUnavailabilityList( List<Unavailability__c> unavailabilityLst, Operator__c operator) {
        
        List<Unavailability> unavailabilityResult = new List<Unavailability>();
        for(Unavailability__c unavailability : unavailabilityLst) {
            if(unavailability.Operator__c == operator.Id) {
                unavailabilityResult.add( new Unavailability(
                    unavailability.Id,
                    ''+unavailability.StartTime__c.date(),
                    ''+unavailability.StartTime__c.hour(),
                    ''+unavailability.StartTime__c.minute(),
                    ''+unavailability.EndTime__c.date(),
                    ''+unavailability.EndTime__c.hour(),
                    ''+unavailability.EndTime__c.minute(),
                    unavailability.Operator__c,
                    unavailability.Reason__c
                ));
            }
        }

        return unavailabilityResult;
        
    }

    private static Boolean checkPreviousWorkOrder(Coil_Usage__c coil, List<Scheduling__c> scheduleLst, List<Coil_Usage__c> coils) {
        Boolean result = false;
        List<Scheduling__c> relatedSchedules = new List<Scheduling__c>();
        Scheduling__c currentSchedule = new Scheduling__c();
        for(Scheduling__c schedule : scheduleLst) {
            if(schedule.WorkOrder__c == coil.Work_Order_No__c) {
                currentSchedule = schedule;
            }
        }
        for(Scheduling__c schedule : scheduleLst) {
            if(currentSchedule != null) {
                if(currentSchedule.Operator__c == schedule.Operator__c) relatedSchedules.add(schedule);
            }
        }


        
        if(!relatedSchedules.isEmpty()) {
            Boolean isSorted = false;
            Scheduling__c buf = new Scheduling__c();
            while(!isSorted) {
                isSorted = true;
                for (Integer i = 0; i < relatedSchedules.size()-1; i++) {
                    if(relatedSchedules[i].EndTime__c > relatedSchedules[i+1].EndTime__c){
                        isSorted = false;
                        buf = relatedSchedules[i];
                        relatedSchedules[i] = relatedSchedules[i+1];
                        relatedSchedules[i+1] = buf;
                    }
                }
            }
            Scheduling__c previousSchedule = relatedSchedules[relatedSchedules.size()-1];
            if(previousSchedule.Machine__c == currentSchedule.Machine__c) {
                List<Coil_Usage__c> previousCoils = new List<Coil_Usage__c>();
                for(Coil_Usage__c coilTmp : coils) {
                    if(previousSchedule.WorkOrder__c == coilTmp.Work_Order_No__c) {
                        previousCoils.add(coilTmp);
                    }
                }
                for(Coil_Usage__c coilU : previousCoils) {
                    if(coilU.Coil_ID__r.Id == coil.Coil_ID__r.Id && coilU.IsScanned__c == true) result = true;
                }
            }
        }
        return result;
        
    }
    
    private static List<Coil_Usage__c> getCoilUsageByWorkOrderId(Set<Id> woIds) {
        return [
            SELECT Id, Work_Order_No__c, Coil_ID__r.Material_Description__c, Coil_ID__r.Name, Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Total_Linear_Ft_used__c, Coil_ID__r.Coil_Used_Completely__c, IsScanned__c, IsBundleScanned__c
            FROM Coil_Usage__c
            WHERE Work_Order_No__c IN :woIds
        ];
    }

    private static List<Machine__c> getMachineByScheduling(List<Scheduling__c> scheduleLst) {
        List<Machine__c> machines = new List<Machine__c>();
        Set<Id> machineIds = new Set<Id>();
        for(Scheduling__c schedule : scheduleLst) {
            if(schedule.Machine__c != null && !machineIds.contains(schedule.Machine__c)) {
                machineIds.add(schedule.Machine__c);
                machines.add(schedule.Machine__r);
            }
        }

        return machines;
    }

    public static Map<Id, Set<String>> getOperatorsNamesForScheduling(Set<Id> woIds) {
        Map<Id, Set<String>> resultMap = new Map<Id, Set<String>>();
        List<Scheduling__c> scheduleLst = [SELECT Id, Operator__r.Name, Is_First_Step__c, WorkOrder__c FROM Scheduling__c WHERE WorkOrder__c IN :woIds];
        for(Id woId : woIds) {
            Set<String> names = new Set<String>();
            for(Scheduling__c schedule : scheduleLst) {
                if(schedule.WorkOrder__c == woId) names.add(schedule.Operator__r.Name);
            }
            resultMap.put(woId, names);
        }
        return resultMap;
    }

    private static List<Operator__c> getOperatorsById(List<Id> operatorIds, String typeOfDay) {

        String scheduleQuery = '(SELECT Id, Operator__c, WorkOrder__c, Is_First_Step__c FROM Scheduling__r WHERE WorkOrder__c != null),';
        String overtimeQuery = ' (SELECT Id, Start_Time__c, End_Time__c, Operator__c, Reason__c FROM Overtime__r WHERE Start_Time__c = ' + typeOfDay + ' AND End_Time__c = ' + typeOfDay+ ')';
        String query = 'SELECT Id, Name, UserName__c, Is_Active__c, ' + scheduleQuery + overtimeQuery +  ' FROM Operator__c WHERE Id IN :operatorIds AND Is_Active__c = true';
        return Database.query(query);
    }

    private static List<Operator__c> getAllActiveOperators(String typeOfDay){ 

        String scheduleQuery = '(SELECT Id, Operator__c, WorkOrder__c, Is_First_Step__c FROM Scheduling__r WHERE WorkOrder__c != null),';
        String overtimeQuery = ' (SELECT Id, Start_Time__c, End_Time__c, Operator__c, Reason__c FROM Overtime__r WHERE Start_Time__c = ' + typeOfDay  + ' AND End_Time__c = ' + typeOfDay +  ')';
        String query = 'SELECT Id, Name, UserName__c, Is_Active__c, ' + scheduleQuery + overtimeQuery + ' FROM Operator__c WHERE Is_Active__c = true';
        System.debug('operator query');
        System.debug(query);
        return Database.query(query);
    }

    private static List<Scheduling__c> getRelatedScheduling(List<Id> operatorIds, String typeOfDay) {
        System.debug('getRelatedScheduling');
        System.debug(operatorIds);
        System.debug(typeOfDay);
        List<Scheduling__c> scheduleLst = new List<Scheduling__c>();
        //Work_Day_Length__mdt dayLength = getDayLength();
        String machineQuery = ' Machine__r.Name, Machine__c, Machine__r.Color__c,';
        String workOrderQuery = ' WorkOrder__r.Status__c, WorkOrder__r.Name, WorkOrder__c, WorkOrder__r.Net_Qty_Remaining__c, WorkOrder__r.IsMachineSettled__c, WorkOrder__r.IsPackagingInstructions__c, WorkOrder__r.Overall_Packaging_Instructions__c, WorkOrder__r.Maintenance_PDF__c, WorkOrder__r.Maintenance_Order__c, WorkOrder__r.Machine__c, WorkOrder__r.Maintenance_Machine_Clear__c, WorkOrder__r.Pre_Schedule_Bundle_Completed__c, WorkOrder__r.Pre_Step_Machine__c, WorkOrder__r.Record_Type_Dev_Name__c, WorkOrder__r.Product_to_Manufacture__c, WorkOrder__r.Product_to_Manufacture_Description__c, WorkOrder__r.Product_to_Manufacture__r.Name, WorkOrder__r.IsMachineSettled_Part2__c, WorkOrder__r.IsPackagingInstructions_Part2__c';
        String dbQuery = 'SELECT Id, Name, IsUrgent__c, EndTime__c, StartTime__c, Operator__c, Operator__r.Name, Maintenance__c, Is_First_Step__c, '+ machineQuery + workOrderQuery +' FROM Scheduling__c WHERE Operator__c IN :operatorIds AND (StartTime__c  = ' + typeOfDay + ' OR EndTime__c = '+ typeOfDay + ')';
        
        System.debug('getRelatedScheduling query');
        System.debug(dbQuery);
        return Database.query(dbQuery);
    }

    private static List<Unavailability__c> getOperatorUnavailability(List<Id> operatorIds, String typeOfDay) {
        String dateCriteria = ' AND StartTime__c  <= ' + typeOfDay + ' AND ' + 'EndTime__c >= ' + typeOfDay;
        String dbQuery = 'SELECT Id, StartTime__c, EndTime__c, Operator__c, Reason__c FROM Unavailability__c WHERE Operator__c IN :operatorIds' + dateCriteria;
        System.debug('getOperatorUnavailability query');
        System.debug(dbQuery);
        return Database.query(dbQuery);
    }

    private static User getUserById (Id userId){
        return [
            SELECT Id, Name, UserRole.Name 
            FROM User
            WHERE Id = : userId
            LIMIT 1
        ]; 
    }

    private static List<Operator__c> getOperatorDataByUserName (String userName) {
        return [
            SELECT Id, UserName__c, Password__c
            FROM Operator__c
            WHERE UserName__c = :userName
            LIMIT 1
        ];
    }

    private static List<WorkOrder__c> getWorkOrderById(String woId) {
        return [
            SELECT Id, IsMachineSettled__c, IsPackagingInstructions__c, Pre_Schedule_Bundle_Completed__c, Pre_Step_Machine__c, (SELECT Id,IsScanned__c from Coil_Usages__r)
            FROM WorkOrder__c
            WHERE Id = :woId
            LIMIT 1
        ];
    }

    private static String getTypeOfDayValue(String typeOfDay) {
        Map<String, String> dayTypesMap = new Map<String, String> {
            'Yesterday' => 'YESTERDAY',
            'Today' => 'TODAY',
            'Tomorrow' => 'TOMORROW'
        };

        return dayTypesMap.get(typeOfDay);
    }
   


    public class DataResult{
        @AuraEnabled public WorkDayLength dayLength {get;set;}
        @AuraEnabled public List<Operator> operators {get;set;}
        @AuraEnabled public List<Machine__c> machines {get;set;}

        public DataResult() {
            this.dayLength = null;
            this.operators = null;
            this.machines = null;
        }

        public DataResult(WorkDayLength dayLength, List<Operator> operators, List<Machine__c> machines) {
            this();
            this.dayLength = dayLength;
            this.operators = operators;
            this.machines = machines;
        }
    }

    public class WorkDayLength {
        @AuraEnabled public Integer startHours {get;set;}
        @AuraEnabled public Integer startMinutes {get;set;}
        @AuraEnabled public Integer endHours {get;set;}
        @AuraEnabled public Integer endMinutes {get;set;}

        public WorkDayLength() {
            this.startHours = null;
            this.startMinutes = null;
            this.endHours = null;
            this.endMinutes = null;
        }

        public WorkDayLength(
            Integer startHours,
            Integer startMinutes,
            Integer endHours,
            Integer endMinutes
        ) {
            this();
            this.startHours = startHours;
            this.startMinutes = startMinutes;
            this.endHours = endHours;
            this.endMinutes = endMinutes;
        }
    }

    public class Operator {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String name {get; set;}
        @AuraEnabled public List<Scheduling> scheduling {get; set;}
        @AuraEnabled public List<Unavailability> unavailability {get;set;}

        public Operator() {
            this.id = null;
            this.name = null;
            this.scheduling = null;
            this.unavailability = null;
        }

        public Operator(
            String id,
            String name,
            List<Scheduling> scheduling,
            List<Unavailability> unavailability
        ) {
            this();
            this.id = id;
            this.name = name;
            this.scheduling = scheduling;
            this.unavailability = unavailability;
        }
    }

    public class Scheduling {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String startHours {get;set;}
        @AuraEnabled public String startMinutes {get;set;}
        @AuraEnabled public String endHours {get;set;}
        @AuraEnabled public String endMinutes {get;set;}
        @AuraEnabled public String schedulingLength {get;set;}
        @AuraEnabled public String endDate {get;set;}
        @AuraEnabled public String startDate {get;set;}
        @AuraEnabled public Machine machine {get;set;}
        @AuraEnabled public WorkOrderWr workOrder {get;set;}
        @AuraEnabled public Boolean isUrgent {get;set;}
        @AuraEnabled public Boolean maintenance {get;set;}
        @AuraEnabled public Boolean isFirstStep {get;set;}

        public Scheduling() {
            this.id = null;
            this.name = null;
            this.startHours = null;
            this.startMinutes = null;
            this.endHours = null;
            this.endMinutes = null;
            this.schedulingLength = null;
            this.endDate = null;
            this.startDate = null;
            this.machine = null;
            this.workOrder = null;
            this.isUrgent = null;
            this.maintenance = null;
            this.isFirstStep = null;
        }

        public Scheduling(
            String id,
            String name,
            String startHours,
            String startMinutes,
            String endHours,
            String endMinutes,
            String schedulingLength,
            String endDate,
            String startDate,
            Machine machine,
            WorkOrderWr workOrder,
            Boolean isUrgent,
            Boolean maintenance,
            Boolean isFirstStep
        ) {
            this();
            this.id = id;
            this.name = name;
            this.startHours = startHours;
            this.startMinutes = startMinutes;
            this.endHours = endHours;
            this.endMinutes = endMinutes;
            this.schedulingLength = schedulingLength;
            this.endDate = endDate;
            this.startDate = startDate;
            this.machine = machine;
            this.workOrder = workOrder;
            this.isUrgent = isUrgent;
            this.maintenance = maintenance;
            this.isFirstStep = isFirstStep;
        }
    }

    public class Machine {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String color {get;set;}

        public Machine() {
            this.id = null;
            this.name = null;
            this.color = null;
        }

        public Machine(String id, String name, String color) {
            this();
            this.id = id;
            this.name = name;
            this.color = color;
        }
    }

    public class WorkOrderWr{
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String packagingInstructions {get;set;}
        @AuraEnabled public Set<String> operators {get;set;}
        @AuraEnabled public String status {get;set;}
        @AuraEnabled public Boolean isMachineSettled {get;set;}
        @AuraEnabled public Boolean isPackagingInstructions {get;set;}
        @auraEnabled public Boolean coilsScanned {get;set;}
        @AuraEnabled public List<CoilUsage> coils {get;set;}
        @AuraEnabled public String maintenancePDFURL {get;set;}
        @AuraEnabled public Boolean maintenanceOrder {get;set;}
        @AuraEnabled public String machine {get;set;}
        @AuraEnabled public Boolean maintenanceMachineClear {get;set;}
        @AuraEnabled public Boolean preScheduleBundleCompleted {get;set;}
        @AuraEnabled public String preStepMachine {get;set;}
        @AuraEnabled public String recordTypeDevName {get;set;}
        @AuraEnabled public String productToManufacture {get;set;}
        @AuraEnabled public String productToManufactureDescription {get;set;}
        @AuraEnabled public String productToManufactureName {get;set;}
        @AuraEnabled public Boolean isMachineSettledPart2 {get;set;}
        @AuraEnabled public Boolean isPackagingInstructionsPart2 {get;set;}

        public WorkOrderWr() {
            this.id = null;
            this.name = null;
            this.packagingInstructions = null;
            this.operators = null;
            this.status = null;
            this.isMachineSettled = null;
            this.isPackagingInstructions = null;
            this.coilsScanned = null;
            this.coils = null;
            this.maintenancePDFURL = null;
            this.maintenanceOrder = null;
            this.machine = null;
            this.maintenanceMachineClear = null;
            this.preScheduleBundleCompleted = null;
            this.preStepMachine = null;
            this.recordTypeDevName = null;
            this.productToManufacture = null;
            this.productToManufactureDescription = null;
            this.productToManufactureName = null;
            this.isMachineSettledPart2 = null;
            this.isPackagingInstructionsPart2 = null;
        }

        public WorkOrderWr(
            String id,
            String name,
            String packagingInstructions,
            Set<String> operators,
            String status,
            Boolean isMachineSettled,
            Boolean isPackagingInstructions,
            Boolean coilsScanned,
            List<CoilUsage> coils,
            String maintenancePDFURL,
            Boolean maintenanceOrder,
            String machine,
            Boolean maintenanceMachineClear,
            Boolean preScheduleBundleCompleted,
            String preStepMachine,
            String recordTypeDevName,
            String productToManufacture,
            String productToManufactureDescription,
            String productToManufactureName,
            Boolean isMachineSettledPart2,
            Boolean isPackagingInstructionsPart2
        ) {
            this();
            this.id = id;
            this.name = name;
            this.packagingInstructions = packagingInstructions;
            this.operators = operators;
            this.status = status;
            this.isMachineSettled = isMachineSettled;
            this.isPackagingInstructions = isPackagingInstructions;
            this.coilsScanned = coilsScanned;
            this.coils = coils;
            this.maintenancePDFURL = maintenancePDFURL;
            this.maintenanceOrder = maintenanceOrder;
            this.machine = machine;
            this.maintenanceMachineClear = maintenanceMachineClear;
            this.preScheduleBundleCompleted = preScheduleBundleCompleted;
            this.preStepMachine = preStepMachine;
            this.recordTypeDevName = recordTypeDevName;
            this.productToManufacture = productToManufacture;
            this.productToManufactureDescription = productToManufactureDescription;
            this.productToManufactureName = productToManufactureName;
            this.isMachineSettledPart2 = isMachineSettledPart2;
            this.isPackagingInstructionsPart2 = isPackagingInstructionsPart2;
        }
    }

    public class CoilUsage {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String coilInventory {get;set;}
        @AuraEnabled public Boolean replaceButtonDisabled {get;set;}
        @AuraEnabled public String Total_Linear_Ft_Remaining {get;set;}
        @AuraEnabled public String materialDescription {get;set;}
        @AuraEnabled public Boolean isScanned {get;set;}
        @AuraEnabled public Boolean isBundleScanned {get;set;}
        @AuraEnabled public Decimal woQtyRemaining {get;set;}
        @AuraEnabled public String woId {get;set;}



        public CoilUsage() {
            this.id = null;
            this.name = null;
            this.coilInventory = null;
            this.replaceButtonDisabled = null;
            this.Total_Linear_Ft_Remaining = null;
            this.materialDescription = null;
            this.isScanned = null;
            this.isBundleScanned = null;
            this.woQtyRemaining = null;
            this.woId = null;
        }

        public CoilUsage(
            String id,
            String name,
            String coilInventory,
            Boolean replaceButtonDisabled,
            String Total_Linear_Ft_Remaining,
            String materialDescription,
            Boolean isScanned,
            Boolean isBundleScanned,
            Decimal woQtyRemaining,
            String woId
        ) {
            this();
            this.id = id;
            this.name = name;
            this.coilInventory = coilInventory;
            this.replaceButtonDisabled = replaceButtonDisabled;
            this.Total_Linear_Ft_Remaining = Total_Linear_Ft_Remaining;
            this.materialDescription = materialDescription;
            this.isScanned = isScanned;
            this.isBundleScanned = isBundleScanned;
            this.woQtyRemaining = woQtyRemaining;
            this.woId = woId;
        }
    }

    public class Unavailability {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String startDate {get;set;}
        @AuraEnabled public String startHours {get;set;}
        @AuraEnabled public String startMinutes {get;set;}
        @AuraEnabled public String endDate {get;set;}
        @AuraEnabled public String endHours {get;set;}
        @AuraEnabled public String endMinutes {get;set;}
        @AuraEnabled public String operator {get;set;}
        @AuraEnabled public String reason {get;set;}


        public Unavailability() {
            this.id = null;
            this.startDate = null;
            this.startHours = null;
            this.startMinutes = null;
            this.endDate = null;
            this.endHours = null;
            this.endMinutes = null;
            this.operator = null;
            this.reason = null;
        }

        public Unavailability(
            String id,
            String startDate,
            String startHours,
            String startMinutes,
            String endDate,
            String endHours,
            String endMinutes,
            String operator,
            String reason
        ) {
            this();
            this.id = id;
            this.startDate = startDate;
            this.startHours = startHours;
            this.startMinutes = startMinutes;
            this.endDate = endDate;
            this.endHours = endHours;
            this.endMinutes = endMinutes;
            this.operator = operator;
            this.reason = reason;
        }
    }


    public class OrderDetails {
        @AuraEnabled public String productName {get;set;}
        @AuraEnabled public String description {get;set;}
        @AuraEnabled public String profile {get;set;}
        @AuraEnabled public String subProfile1 {get;set;}
        @AuraEnabled public String subProfile2 {get;set;}
        @AuraEnabled public String subProfile3 {get;set;}
        @AuraEnabled public String color {get;set;}
        @AuraEnabled public List<OrderLineItem> orderLineItems {get;set;}

        public OrderDetails() {
            this.productName = null;
            this.description = null;
            this.profile = null;
            this.subProfile1 = null;
            this.subProfile2 = null;
            this.subProfile3 = null;
            this.color = null;
            this.orderLineItems = null;
        }

        public OrderDetails(
            String productName,
            String description,
            String profile,
            String subProfile1,
            String subProfile2,
            String subProfile3,
            String color,
            List<OrderLineItem> orderLineItems
        ) {
            this();
            this.productName = productName;
            this.description = description;
            this.profile = profile;
            this.subProfile1 = subProfile1;
            this.subProfile2 = subProfile2;
            this.subProfile3 = subProfile3;
            this.color = color;
            this.orderLineItems = orderLineItems;
        }

    }

    public class OrderLineItem {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String description  {get;set;}
        @AuraEnabled public String specialNote  {get;set;}
        @AuraEnabled public Decimal totalLength  {get;set;}


        public OrderLineItem() {
            this.id = null;
            this.name = null;
            this.description = null;
            this.specialNote = null;
            this.totalLength = null;
        }

        public OrderLineItem(
            String id,
            String name,
            String description,
            String specialNote,
            Decimal totalLength
        ) {
            this.id = id;
            this.name = name;
            this.description = description;
            this.specialNote = specialNote;
            this.totalLength = totalLength;
        }
    }
    

}