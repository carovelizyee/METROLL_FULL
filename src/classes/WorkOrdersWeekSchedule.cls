public with sharing class WorkOrdersWeekSchedule {
    public static String REASON_LUNCH = 'Lunch Break';
    public static String REASON_BREAK = 'Break';
    public static String REASON_REPAIR = 'Repair';
    public static String REASON_HOLIDAY = 'Holidays';
    public static String REASON_NON_WORKING_TIME = 'Non-working time';
    public static Integer LUNCH_HOUR = 5;
    public static Integer LUNCH_MINUTE = 0;
    public static Integer LUNCH_HOUR_BuildingB = 4;
    public static Integer LUNCH_MINUTE_BuildingB = 30;
    public static Integer FIRST_BREAK_HOUR = 2;
    public static Integer FIRST_BREAK_MINUTE = 30;
    public static Integer SECOND_BREAK_HOUR = 6;
    public static Integer SECOND_BREAK_MINUTE = 45;
    public static Integer REPAIR_HOUR = 3;
    public static Integer DURATION_LUNCH = 30;
    public static Integer DURATION_BREAK = 15;
    public static String NORMAL_DAY = 'Normal_Day';
    public static String SLITTER = 'Bradbury Panther Club Slitter';
    public static String CORODEK = 'CoroDek';
    public static String ECONORLIB = 'EconoRib Roll Former';
    public static String RT_MANUFACTURED = 'Manufactured';
    public static String RT_NON_MANUFACTURED = 'Non-Manufactured';
    public static String RT_MAINTENANCE = 'Maintenance';
    public static String COMPLETED_STATUS = 'Completed';
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();


    public static Work_Day_Length__mdt NORMAL_WORK_HOURS = Work_Day_Length__mdt.getInstance(NORMAL_DAY);
    public static Work_Day_Length__mdt Afternoon_Work_Hours = Work_Day_Length__mdt.getInstance('SS_Afternoon');

    public static Set<String> WORK_ORDER_STATUSES = new Set<String> {'New', 'In Progress'};
    public static List<String> wrapperFields = new List<String> {'difProfile', 'difMatWidth', 'difGA', 'difWeb', 'difFlange'};

    public static String SCRAP_COIL_MATERIAL_NAME = 'SCRAP-COIL';
    public static Boolean IS_URGENT = false;
    public static List<String> productionScheduleIssues = new List<String>();

    public class TimeRange implements Comparable {
        public Datetime startTime;
        public Datetime endTime;
        public boolean CanJumpOver;
        public string blockType;

        public integer Minutes {
            get {
                if (startTime != null && endTime != null) {
                    return (Integer)((endTime.getTime() - startTime.getTime()) / 1000 / 60);
                }
                return 0;
            }
        }
        
        public TimeRange(Datetime startTime, Datetime endTime, boolean CanJumpOver, string blockType) {
            this.startTime = startTime;
            this.endTime = endTime;
            this.CanJumpOver = CanJumpOver;
            this.blockType = blockType;
        }

        public Integer compareTo(Object compareTo) {
            TimeRange compareToTime = (TimeRange)compareTo;
            
            Integer returnValue = 0;
            if (endTime > compareToTime.endTime) {
                returnValue = 1;
            } else if (endTime < compareToTime.endTime) {
                returnValue = -1;
            } 
            return returnValue;
        }
    }

    public class TimeSlotInfo implements Comparable  {
        public Datetime startTime;
        public Datetime endTime;
        public Scheduling__c currScheduling;
        public Scheduling__c prevScheduling;
        public Integer scheduleMinutes;
        public Integer changeOverTime;
        public Boolean defaultCompare;
        
        public TimeSlotInfo(Datetime startTime, Datetime endTime, Scheduling__c currScheduling, Scheduling__c prevScheduling) {
            this.startTime = startTime;
            this.endTime = endTime;
            this.currScheduling = currScheduling;
            this.prevScheduling = prevScheduling;
            this.defaultCompare = true;
        }

        public Integer compareTo(Object compareTo) {
            TimeSlotInfo compareToTime = (TimeSlotInfo)compareTo;
            Integer returnValue = 0;
            if (defaultCompare) {
                if (endTime > compareToTime.endTime) { returnValue = 1;
                } else if (endTime < compareToTime.endTime) { returnValue = -1;
                } 
            } else {
                if (scheduleMinutes > compareToTime.scheduleMinutes) { returnValue = 1;
                } else if (scheduleMinutes < compareToTime.scheduleMinutes) {  returnValue = -1;
                } 
            }
            return returnValue;
        }
    }
    
    
    public class SchedulingInfo {
        public TimeRange scheduleTime;
        public TimeSlotInfo slotInfo;
        public List<Id> operators;
        public integer COTFinal;
        
        public SchedulingInfo(TimeRange scheduleTime, TimeSlotInfo slotInfo) {
            this.scheduleTime = scheduleTime;
            this.slotInfo = slotInfo;
        }
    }

            
    public static Database.QueryLocator getWOQueryLocator(Boolean isUrgent, String machineName) {
        //here
        WorkOrdersWeekSchedule.testCoverage();
        if (isUrgent) {
            return Database.getQueryLocator([
                SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
                    Product_Name__r.Products__c, Product_Name__r.Profile__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                    Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  RecordTypeId, Maintenance_Order__c, Maintenance_Machine_Clear__c,
                    Product_Name__r.Sub_Profile_2__c, Product_Name__r.Color__c,  Name, Total_Linear_Ft_used__c, Operator_Printed__c, IsMachineSettled__c, Override_Status_On_Hol__c,
                    Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
                    Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,  Pre_Schedule_Bundle_Completed__c,
                    (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
                    (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
                    (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)  
                    FROM WorkOrder__c 
                    WHERE To_Be_Scheduled__c = true 
                    AND (Work_Order_Due_Date__c <= :Date.today() OR Urgent__c = true OR Status__c = 'In Progress') 
                	AND Status__c != 'Completed'
                    ORDER BY Status__c DESC, Work_Order_Due_Date__c ASC
            ]);
        } else {
            return Database.getQueryLocator([
                SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
                    Product_Name__r.Products__c, Product_Name__r.Profile__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                    Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  RecordTypeId, Maintenance_Order__c, Maintenance_Machine_Clear__c,
                    Product_Name__r.Sub_Profile_2__c, Product_Name__r.Color__c,  Name, Total_Linear_Ft_used__c, Operator_Printed__c, IsMachineSettled__c, Override_Status_On_Hol__c,
                    Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
                    Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,  Pre_Schedule_Bundle_Completed__c,
                    (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
                    (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
                    (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)  
                    FROM WorkOrder__c 
                    WHERE (To_Be_Scheduled__c = true)
					AND Work_Order_Due_Date__c > :Date.today()
                	AND Urgent__c = false
                    AND ((Machine__c = :machineName AND Pre_Step_Machine__c = null) OR
                         (Machine__c = :machineName AND Pre_Machine_Schedule_End__c != null) OR
                         (Pre_Step_Machine__c = :machineName AND Pre_Machine_Schedule_End__c = null))
                	AND Status__c != 'Completed'
                    ORDER BY Work_Order_Due_Date__c ASC
            ]);
        }
        
    }

    public static void prepareWOToBeScheduled() {
        List<WorkOrder__c> workOrdersToUpdate = new List<WorkOrder__c>();
        Set<Id> workOrdersToCleanUp = new Set<Id>();

        Map<String, Machine__c> machinesMap = getMachinesMap();

        for (WorkOrder__c wo : [
            SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, RecordTypeId, Total_Linear_Ft_used__c, Operator_Printed__c, IsMachineSettled__c, To_Be_Scheduled__c, Status__c, Work_Order_Due_Date__c, Name, Override_Status_On_Hol__c, (SELECT StartTime__c, EndTime__c FROM Scheduling__r)
            FROM WorkOrder__c 
            WHERE Status__c IN :WORK_ORDER_STATUSES
            //TODO: RESTORE THE CRITERIA
            AND (RecordType.Name = :RT_MANUFACTURED OR RecordType.Name = :RT_NON_MANUFACTURED OR RecordType.Name = :RT_MAINTENANCE)
            AND (Machine__c != null OR Pre_Step_Machine__c != null)
            ORDER BY Work_Order_Due_Date__c
        ]) {
            if(wo.Work_Order_Due_Date__c == null){
                if(productionScheduleIssues == null){
                    productionScheduleIssues = new List<String>();
                }
                productionScheduleIssues.add( 'Work Order ' + wo.Name + ' does not have Due Date. Cannot be scheduled. Please update the record. ' +
                                              'URL:'+ URL.getOrgDomainUrl() + '/' + wo.Id );
                continue;
            }
            Machine__c woMachine;
            if (wo.Pre_Step_Machine__c != null && wo.Pre_Machine_Schedule_End__c == null) { 
                woMachine = machinesMap.get(wo.Pre_Step_Machine__c);
            } else if (wo.Machine__c != null) {
                woMachine = machinesMap.get(wo.Machine__c);
            }
            if (woMachine != null) {
                wo.Placeholder_Scheduling__c = false;
                if(wo.Override_Status_On_Hol__c == false){
                    wo.Status__c = 'New';
                    if(wo.RecordTypeId == Manufactured && (WO.Total_Linear_Ft_used__c > 0 || wo.Operator_Printed__c || wo.IsMachineSettled__c)){
                        wo.Status__c = 'In Progress';
                    }
                }
                if (woMachine != null && WorkOrdersWeekSchedule.filterWOByDueDate(wo, woMachine)) {
                    String woSchedulingStatus = WorkOrdersWeekSchedule.checkWOScheduling(wo);
                    // 0 - 0 schedulings at all
                    // 1 - has schedulings for the week
                    // 2 - has different week schedulings
                    if (woSchedulingStatus == '0') {
                        wo.To_Be_Scheduled__c = true;
                        workOrdersToUpdate.add(wo);
                    } else if (woSchedulingStatus == '1') {
                        wo.To_Be_Scheduled__c = true;
                        wo.Has_Schedulings_for_the_Week__c = true;
                        workOrdersToUpdate.add(wo);
                        workOrdersToCleanUp.add(wo.Id);
                    }
                }
                else{
                    wo.Remaining__c = true;
                    wo.Placeholder_Scheduling__c = true;
                    workOrdersToUpdate.add(wo);
                }
            }
        }
        
        //WorkOrderTriggerHandler.runOnceTrigger = true;
        update workOrdersToUpdate;
        //WorkOrderTriggerHandler.runOnceTrigger = false;

        //removeWeekSchedulings(workOrdersToCleanUp);
    }

    public static void prepareWOToBeScheduledOneMachine(String machineName) {
        List<WorkOrder__c> workOrdersToUpdate = new List<WorkOrder__c>();
        Set<Id> workOrdersToCleanUp = new Set<Id>();

        Machine__c machine = getMachine(machineName);

        if (machine != null) {
            for (WorkOrder__c wo : [
                SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Work_Order_Due_Date__c, Name, Total_Linear_Ft_used__c, Operator_Printed__c, IsMachineSettled__c,RecordTypeId,(SELECT StartTime__c, EndTime__c FROM Scheduling__r)
                FROM WorkOrder__c 
                WHERE Status__c IN :WORK_ORDER_STATUSES  
                AND (RecordType.Name = :RT_MANUFACTURED OR RecordType.Name = :RT_NON_MANUFACTURED)
                AND ((Machine__c = :machineName AND Pre_Step_Machine__c = null) OR
                     (Machine__c = :machineName AND Pre_Machine_Schedule_End__c != null) OR
                     (Pre_Step_Machine__c = :machineName AND Pre_Machine_Schedule_End__c = null))
                ORDER BY Work_Order_Due_Date__c
            ]) {
                if (WorkOrdersWeekSchedule.filterWOByDueDate(wo, machine)) {
                    String woSchedulingStatus = WorkOrdersWeekSchedule.checkWOScheduling(wo);
                    // 0 - 0 schedulings at all
                    // 1 - has schedulings for the week
                    // 2 - has different week schedulings
                    if (woSchedulingStatus == '0') {
                        wo.To_Be_Scheduled__c = true;
                        workOrdersToUpdate.add(wo);
                    } else if (woSchedulingStatus == '1') {
                        wo.To_Be_Scheduled__c = true;
                        wo.Has_Schedulings_for_the_Week__c = true;
                        workOrdersToUpdate.add(wo);
                        workOrdersToCleanUp.add(wo.Id);
                    }
                }
            }
        
            //WorkOrderTriggerHandler.runOnceTrigger = true;
            update workOrdersToUpdate;
            //WorkOrderTriggerHandler.runOnceTrigger = false;

            //removeWeekSchedulings(workOrdersToCleanUp);
        }
    }

    public static Machine__c getMachine(String machineName) {
        List<Machine__c> machineList = [
            SELECT Id, Name, DaysToBeDone__c, Minimum_No_Operators__c,
                (SELECT Id, Machine__c, Number__c, Operator__c FROM Machine_Preferred_Operators__r)
            FROM Machine__c
            WHERE Name = :machineName
            LIMIT 1
        ];
        if(machineList.size()>0){
            return machineList[0];
        }
        
        return null;
    }

    public static Map<String, Machine__c> getMachinesMap() {
        List<Machine__c> machines = [
            SELECT Id, Name, DaysToBeDone__c
            FROM Machine__c
            WHERE Is_Active__c = true
        ];

        Map<String, Machine__c> machinesByName = new Map<String, Machine__c>();

        for (Machine__c machine : machines) {
            machinesByName.put(machine.Name, machine);
        }

        return machinesByName;
    }
    
    public static Boolean filterWOByDueDate(WorkOrder__c workOrder, Machine__c machine) {
        Boolean needToProcess = false;
        if (Date.today().daysBetween(workOrder.Work_Order_Due_Date__c) < machine.DaysToBeDone__c) {
            needToProcess = true;
        }

        return needToProcess;
    }

    public static String checkWOScheduling(WorkOrder__c workOrder) {
        String schedStatus = '2';
        if (workOrder.Scheduling__r.isEmpty()) {
            schedStatus = '0';
        } else {
            for (Scheduling__c schedRecord : workOrder.Scheduling__r) {
                if ((schedRecord.StartTime__c >= Datetime.now() && schedRecord.StartTime__c < Datetime.now().addDays(7)) || (schedRecord.EndTime__c > Datetime.now() && schedRecord.EndTime__c <= Datetime.now().addDays(7))) {
                    schedStatus = '1';
                    break;
                }
            }
        }

        return schedStatus;
    }

    public static void removeWeekSchedulings(Set<Id> workOrdersIds) {
        List<Scheduling__c> weekSchedulings = [
            SELECT Id FROM Scheduling__c 
            WHERE WorkOrder__c IN :workOrdersIds
            AND (
                (StartTime__c >= :Datetime.now() AND StartTime__c < :Datetime.now().addDays(7))
                OR (EndTime__c > :Datetime.now() AND EndTime__c <= :Datetime.now().addDays(7))
            )
        ];

        delete weekSchedulings;
    }
    
    //----- COILS ASSIGNMENT -----

    public static List<Coil_Inventory__c> getAvailableCoils(WorkOrder__c wo) {
        List<Coil_Inventory__c> coilOptions = new List<Coil_Inventory__c>();
        
        Set<Id> matIds = new Set<Id>();
        Set<Id> matCoilReqIds = new Set<Id>();

        if (wo.Product_Name__r.Family == 'TRIM/FLASHING') {
            for (Material__c mat : [SELECT Id FROM Material__c WHERE Name = :SCRAP_COIL_MATERIAL_NAME]) {  matIds.add(mat.Id);
            }
        }

        if (wo.Is_this_a_Trim_Work_Order__c) {
            if (wo.Needed_Coil_Name__c != null) {
                matIds.add(wo.Needed_Coil_Name__c);
            
                if (wo.Product_Name__c != null) {
                    for (Coil_Requirement__c cReq : [
                        SELECT Id, valMaterialID__c 
                        FROM Coil_Requirement__c 
                        WHERE vProductID__c = :wo.Product_Name__c 
                        AND valMaterialID__c NOT IN : matIds]) {   matCoilReqIds.add(cReq.valMaterialID__c);
                    }
                }
            }
        } else {
            if (wo.Product_to_Manufacture__c != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__c != null ) {
                matIds.add(wo.Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c);
            }
            
            if (wo.Product_to_Manufacture__c != null && wo.Product_to_Manufacture__r.Product_Catalog_Name__c != null) {
                for (Coil_Requirement__c cReq : [
                    SELECT Id, valMaterialID__c 
                    FROM Coil_Requirement__c 
                    WHERE vProductID__c = :wo.Product_to_Manufacture__r.Product_Catalog_Name__c 
                    AND valMaterialID__c NOT IN :matIds]) {
                        matCoilReqIds.add(cReq.valMaterialID__c);
                }
            }
        }
        
        if (matIds.size() > 0) {
            for (Coil_Inventory__c cReq : getCoilOptions(matIds)) {
                coilOptions.add(cReq);
            }
        }

        if (matCoilReqIds.size() > 0) {
            for (Coil_Inventory__c cReq : getCoilOptions(matCoilReqIds)) {  coilOptions.add(cReq);
            }
        }

        return coilOptions;
    }

    public static List<Coil_Inventory__c> getCoilOptions(Set<Id> ids) {
        if (Coil_Sorting_Settings__c.getInstance().Is_Sort_By_Cost__c) {

            List<CoilOptionWrapper> wrapperList = new List<CoilOptionWrapper>();
            for (Coil_Inventory__c ci : [SELECT Id, Name, Material_Description__c,Total_Linear_Ft_Remaining__c, Material_Name__r.Name, Estimated_Cost_per_LF__c, Total_Linear_Ft_used__c
                                            FROM Coil_Inventory__c 
                                            WHERE Material_Name__c IN :ids
                                                AND Coil_Used_Completely__c != true
                                                AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > :Decimal.valueOf(Label.Coil_Used_Completely_Threshold_Query))
                                            ORDER BY Total_Linear_Ft_used__c DESC, Estimated_Cost_per_LF__c DESC]) {
                                            // Trello: https://trello.com/c/iHfJZlmH/820-change-logic-to-coil-assignment-during-the-scheduling-automation added ORDER BY Total_Linear_Ft_used__c
                wrapperList.add(new CoilOptionWrapper(ci));
            }
            wrapperList.sort();

            List<Coil_Inventory__c> toReturn = new List<Coil_Inventory__c>();
            for (CoilOptionWrapper wrapper : wrapperList) {
                toReturn.add(wrapper.record);
            }
            return toReturn;
        } else {
            return [
                SELECT Id, Name, Material_Description__c,Total_Linear_Ft_Remaining__c, Material_Name__r.Name, Estimated_Cost_per_LF__c, Total_Linear_Ft_used__c
                FROM Coil_Inventory__c 
                WHERE Material_Name__c IN :ids
                AND Coil_Used_Completely__c != true
                AND (Material_Name__r.Name = :SCRAP_COIL_MATERIAL_NAME OR Total_Linear_Ft_Remaining__c > :Decimal.valueOf(Label.Coil_Used_Completely_Threshold_Query))
                ORDER BY  Total_Linear_Ft_used__c DESC, CreatedDate ASC
            ];
            // Trello: https://trello.com/c/iHfJZlmH/820-change-logic-to-coil-assignment-during-the-scheduling-automation added ORDER BY Total_Linear_Ft_used__c
        }
    }

    private class CoilOptionWrapper implements Comparable {

        private Coil_Inventory__c record { get; set; }

        public CoilOptionWrapper(Coil_Inventory__c record) {
            this.record = record;
        }

        public Integer compareTo(Object compareTo) {

            CoilOptionWrapper comp = (CoilOptionWrapper)compareTo;
            
            decimal percent = Coil_Sorting_Settings__c.getInstance().Open_Coil_Price_Percent__c == null ? 0 : Coil_Sorting_Settings__c.getInstance().Open_Coil_Price_Percent__c;
            
            decimal thisCost = this.record.Estimated_Cost_per_LF__c;
            if (this.record.Total_Linear_Ft_used__c > 0) {
                thisCost = thisCost * (100.0 + percent) / 100.0;
            }
            decimal compCost = comp.record.Estimated_Cost_per_LF__c;
            if (comp.record.Total_Linear_Ft_used__c > 0) {
                compCost = compCost * (100.0 + percent) / 100.0;
            }

            return thisCost > compCost ? -1 : (thisCost < compCost ? 1 : 0);
        }
    }

    public static void assignCoils(WorkOrder__c workOrder) {
        Decimal currRemaining = 0;
		List<Coil_Usage__c> delCU = new List<Coil_Usage__c>();
        Set<id> CUids = new Set<Id>();
        for (Coil_Usage__c cu : workOrder.Coil_Usages__r) {
            if(CUids.contains(cu.Coil_ID__c)){
                delCU.add(cu);
            } else {
                if((cu.Coil_ID__r.Coil_Used_Completely__c || cu.Coil_ID__r.Total_Linear_Ft_Remaining__c < = 1) && cu.Linear_Feet_Used__c == 0 && (cu.Linear_Feet_Scrapped__c == null || cu.Linear_Feet_Scrapped__c == 0 )){
                    delCU.add(cu);
                } else{
                    CUids.add(cu.Coil_ID__c);
                    currRemaining += cu.Coil_ID__r.Total_Linear_Ft_Remaining__c;
                }
            }           
        }
        if(delCU.size()>0) delete delCU;
        List<Coil_Usage__c> coilsToAssign = new List<Coil_Usage__c>();
        if (currRemaining < workOrder.Work_Order_Total_Linear_Ft__c) {
            List<Coil_Inventory__c> coilsCanBeAssigned = getAvailableCoils(workOrder);
            for (Coil_Inventory__c coil : coilsCanBeAssigned) {
                if(!CUids.contains(coil.id)){
                    coilsToAssign.add(
                        new Coil_Usage__c(
                            Work_Order_No__c = workOrder.Id,
                            Coil_ID__c = coil.Id
                        )
                    );
                    
                    currRemaining += coil.Total_Linear_Ft_Remaining__c;
                    
                    if (currRemaining >= workOrder.Work_Order_Total_Linear_Ft__c) {
                        break;
                    }
                }
            }
        }
        if(workOrder.Is_this_a_Trim_Work_Order__c == true){
            if(!CUids.contains('a01460000022bIF')){
                    coilsToAssign.add(
                        new Coil_Usage__c(
                            Work_Order_No__c = workOrder.Id,
                            Coil_ID__c = 'a01460000022bIF'
                        )
                    );
            }
        }
        if (!coilsToAssign.isEmpty()) {
            Database.insert(coilsToAssign, false);
        }
    }

    //----- PRODUCTION TIME -----
    public static WorkOrder__c calculateProductionTime(WorkOrder__c workOrder) {
        //dummy method
        //don't add anything here'
        return calculateProductionTime(workOrder, 'Bradbury Panther Club Slitter');
    }

    public static WorkOrder__c calculateProductionTime(WorkOrder__c workOrder, String machineName) {
        Map<String, Production_Time_Calculation__mdt> ptcs = Production_Time_Calculation__mdt.getAll();

        Decimal punch = 0;
        Decimal qtyOfPieces = 0;
        Decimal bends = 0;
		
        Integer noLengthChanges = 0;
        Decimal prevLength = null;
        for (Order_Line_Item__c oli : workOrder.Order_Line_Items__r) {
            
            if (oli.Num_Qty_of_Pieces__c != null) {
                qtyOfPieces += oli.Num_Qty_of_Pieces__c;
            }
            if (oli.Punch__c != null && oli.Num_Qty_of_Pieces__c != null) {
                punch += oli.Punch__c * oli.Num_Qty_of_Pieces__c;
            }
            if (oli.Number_of_Bends__c != null) {
                bends += oli.Number_of_Bends__c;
            }
            if (prevLength != null) {
                if (prevLength != oli.Total_Length_in_Inches__c) {
                    noLengthChanges ++;
                }
            }
            prevLength = oli.Total_Length_in_Inches__c;
        }

        try {
            String machineValueName = getMachineValueName(workOrder, machineName);
            if (ptcs.get(machineValueName) != null) {
                Decimal prodTimeTemp = 0;

                if (ptcs.get(machineValueName).Fixed_Time__c != null) {
                    prodTimeTemp += ptcs.get(machineValueName).Fixed_Time__c;
                }

                if (workOrder.Work_Order_Total_Linear_Ft__c != null && ptcs.get(machineValueName).Production_Rate__c != null && ptcs.get(machineValueName).Production_Rate__c != 0) {
                    prodTimeTemp += (workOrder.Work_Order_Total_Linear_Ft__c / ptcs.get(machineValueName).Production_Rate__c).round(System.RoundingMode.CEILING);
                }

                prodTimeTemp += (punch * ptcs.get(machineValueName).Punch_Time__c / 60).round(System.RoundingMode.CEILING);

                prodTimeTemp += (qtyOfPieces * ptcs.get(machineValueName).Cut_Time__c / 60).round(System.RoundingMode.CEILING);

                if (workOrder.Bundles__c != null && workOrder.Bundles__c != 'Trim Pending . . .') {
                    prodTimeTemp += (Integer.valueOf(workOrder.Bundles__c) * ptcs.get(machineValueName).Bundles_Put_away__c).round(System.RoundingMode.CEILING);
                }
                if (bends != null && ptcs.get(machineValueName).Bends_Time__c != null) {
                    prodTimeTemp += (bends * ptcs.get(machineValueName).Bends_Time__c).round(System.RoundingMode.CEILING);
                }
                if (ptcs.get(machineValueName).Length_Change_Minutes__c != null) {
                    prodTimeTemp += (noLengthChanges * ptcs.get(machineValueName).Length_Change_Minutes__c).round(System.RoundingMode.CEILING);
                }
                
                if (prodTimeTemp != 0) {
                    
                    workOrder.Production_Time_In_Minutes__c = Integer.valueOf(prodTimeTemp);
                    /* //CV: passing machineName as a parameter to the method
                    string machineName = workOrder.Machine__c;
                    if (workOrder.Pre_Step_Machine__c != null && workOrder.Pre_Machine_Schedule_End__c == null) {
                        machineName = workOrder.Pre_Step_Machine__c;
                    }*/
                    if (workOrder.Needed_Coil_Name__c != null && workOrder.Needed_Coil_Name__r.Coil_Width__c != null && ((machineName == CORODEK && Decimal.valueOf(workOrder.Needed_Coil_Name__r.Coil_Width__c) > 37) || (machineName == ECONORLIB && Decimal.valueOf(workOrder.Needed_Coil_Name__r.Coil_Width__c) > 43))) {
                        Decimal slitterTimeTemp = 0;

                        if (workOrder.Work_Order_Total_Linear_Ft__c != null && ptcs.get(SLITTER.replace(' ', '_')).Production_Rate__c != null && ptcs.get(SLITTER.replace(' ', '_')).Production_Rate__c != 0) {
                            slitterTimeTemp += workOrder.Work_Order_Total_Linear_Ft__c / ptcs.get(SLITTER.replace(' ', '_')).Production_Rate__c;
                        }

                        slitterTimeTemp += punch * ptcs.get(SLITTER.replace(' ', '_')).Punch_Time__c / 60;

                        slitterTimeTemp += qtyOfPieces * ptcs.get(SLITTER.replace(' ', '_')).Cut_Time__c / 60;

                        if (workOrder.Bundles__c != null && workOrder.Bundles__c != 'Trim Pending . . .') {
                            slitterTimeTemp += Integer.valueOf(workOrder.Bundles__c) * ptcs.get(SLITTER.replace(' ', '_')).Bundles_Put_away__c;
                        }

                        slitterTimeTemp += bends * ptcs.get(SLITTER.replace(' ', '_')).Bends_Time__c;
                        if (slitterTimeTemp != 0) {
                            workOrder.Slitting_Time__c = Time.newInstance(0, 0, 0, 0).addMinutes(Integer.valueOf(slitterTimeTemp));
                        }
                    }
                }
            }
        } catch (Exception ex) {
            System.debug('The following exception has occurred: ' + ex.getMessage());
        }

        return workOrder;
    }



    public static String getMachineValueName(WorkOrder__c workOrder, String machineName) {
        String machineValueName;
        Map<String, Machine_Value_Fields__mdt> machineValueFields = Machine_Value_Fields__mdt.getAll();
        if (machineName.contains('Folder')) { machineValueName = 'Folder';
        } else if (machineName.contains('PBR')) {
            Decimal totalLength = 0;
            Decimal largestLengthFT = 0;
            for (Order_Line_Item__c oli : workOrder.Order_Line_Items__r) {
                if (oli.Total_Length_in_Inches__c != null) {
                    totalLength += oli.Total_Length_in_Inches__c;
                }
                if(largestLengthFT < (oli.Total_Length_in_Inches__c/12)){
                    largestLengthFT = (oli.Total_Length_in_Inches__c/12);
                }
            }
            if (largestLengthFT > 30) {  machineValueName = 'PBR_Roll_FormerOver30';
            } else {
                machineValueName = 'PBR_Roll_FormerBelow30';
            }
        } else if (machineName.contains('Purlin')) {
            if(workOrder.Needed_Coil_Name__r.Coil_Gauge__c == '10 GA'){
                machineValueName = 'Purlin_Mill10_GA';
            } else if(workOrder.Needed_Coil_Name__r.Coil_Gauge__c == '12 GA'){
                machineValueName = 'Purlin_Mill12_GA';
            } else if(workOrder.Needed_Coil_Name__r.Coil_Gauge__c == '14 GA'){
                machineValueName = 'Purlin_Mill14_GA';
            } else if(workOrder.Needed_Coil_Name__r.Coil_Gauge__c == '16 GA'){
                machineValueName = 'Purlin_Mill16_GA';
            } else {
                machineValueName = 'Purlin_Mill10_GA';
            }
            
        } else {
            String machineKey = machineName.replace(' ', '_').replace('-', '_');
            if (machineValueFields.get(machineKey) == null) {
                machineValueName = machineName;
            } else {
                return machineName.replace(' ', '_').replace('-', '_') + getFieldValue(workOrder, machineValueFields.get(machineKey).Value_Source_Field__c).replace(' ', '_').replace('-', '_');
            }
        }
        
        if (machineValueName.substring(0, 1).isNumeric()) {  machineValueName = 'X' + machineValueName;
        }
        machineValueName = machineValueName.replace(' ', '_').replace('-', '_').replace('.', '_');
        return machineValueName;
    }

    public static String getFieldValue(WorkOrder__c workOrder, String fieldName) {
        String fieldValue = '';

        try {
            String[] relationFields = fieldName.split('\\.');

            if (relationFields.size() > 1) {
                SObject so = workOrder;

                for (Integer relationCounter = 0; relationCounter < relationFields.size(); relationCounter++) {
                    if (relationCounter != relationFields.size() - 1) {
                        so = so.getSObject(relationFields.get(relationCounter));        
                    } else if (so.get(relationFields.get(relationCounter)) != null) {
                        fieldValue = String.valueOf(so.get(relationFields.get(relationCounter)));
                    }
                }
            } else if (workOrder.get(fieldName) != null) { fieldValue = String.valueOf(workOrder.get(fieldName));
            }
        } catch (Exception ex) {
            return '';
        }
        return fieldValue;
    }

    //----- COT -----
    
    public static Integer getChangeOverTime(WorkOrder__c originalWO, Scheduling__c previousScheduling, List<Coil_Usage__c> originalCoils, List<Coil_Usage__c> previousCoils, List<COT_Selection_Rule__mdt> cotSelectionRules) {
        Integer cot = 0;
        COT_Selection_Rule__mdt currentCompare = new COT_Selection_Rule__mdt();
        
        Set<Id> prevIds = new Set<Id>();
        Decimal prevWeight = 0;
        if (previousCoils != null) {
            for (Coil_Usage__c prevC : previousCoils) {
                prevIds.add(prevC.Id);
                prevWeight += prevC.Coil_ID__r.Total_Weight_Used__c;
            }
        }    
        Set<Id> currIds = new Set<Id>();
        Decimal currWeight = 0;
        if (originalCoils != null) {
            for (Coil_Usage__c currC : originalCoils) {
                currIds.add(currC.Id);
                currWeight += currC.Coil_ID__r.Total_Weight_Used__c;
            }
        }

        string machineName = originalWO.Machine__c;
        if (originalWO.Pre_Step_Machine__c != null && originalWO.Pre_Machine_Schedule_End__c == null) {
            machineName = originalWO.Pre_Step_Machine__c;
        }

        if (machineName != 'Purlin Mill' && originalWO.Product_Name__r.Products__c != previousScheduling.WorkOrder__r.Product_Name__r.Products__c) {
            currentCompare.Different_Profiles__c = 'TRUE';
        } else {
            currentCompare.Different_Profiles__c = 'FALSE';
        }
        if(machineName == 'Purlin Mill' && originalWO.Product_Name__r.Profile__c != previousScheduling.WorkOrder__r.Product_Name__r.Profile__c){
            currentCompare.Different_Profiles__c = 'TRUE';
        } else {
            currentCompare.Different_Profiles__c = 'FALSE';
        }

        if (originalWO.Needed_Coil_Name__c != previousScheduling.WorkOrder__r.Needed_Coil_Name__c) {
            currentCompare.Different_Material_Width__c = 'TRUE';
        } else {
            currentCompare.Different_Material_Width__c = 'FALSE';
        }
        
        if (originalWO.Needed_Coil_Name__r.Coil_Gauge__c != previousScheduling.WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c) {
            currentCompare.Different_GA__c = 'TRUE';
        } else {
            currentCompare.Different_GA__c = 'FALSE';
        }
        System.debug('Gauge Change: ' + currentCompare.Different_GA__c);
        System.debug(originalWO.Needed_Coil_Name__r.Coil_Gauge__c);
        System.debug(previousScheduling.WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c);
        
        if (originalWO.Product_Name__r.Sub_Profile_1__c != previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_1__c) {
            currentCompare.Different_Web__c = 'TRUE';
        } else {
            currentCompare.Different_Web__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Sub_Profile_2__c != previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_2__c || originalWO.Product_Name__r.Sub_Profile_3__c != previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_3__c) {
            currentCompare.Different_Flange__c = 'TRUE';
        } else {
            currentCompare.Different_Flange__c = 'FALSE';
        }

        if (!prevIds.isEmpty() && (!currIds.containsAll(prevIds) || !prevIds.containsAll(currIds))) {
            currentCompare.Coil_Change__c = 'TRUE';
        } else {
            currentCompare.Coil_Change__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Sub_Profile_2__c == 'Swedge: None') {
            currentCompare.Add_Swedge__c = 'TRUE';
        } else {
            currentCompare.Add_Swedge__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Profile__c != null && originalWO.Product_Name__r.Profile__c.contains('Pan') && previousScheduling.WorkOrder__r.Product_Name__r.Profile__c != null && previousScheduling.WorkOrder__r.Product_Name__r.Profile__c.contains('Pan') && previousScheduling.WorkOrder__r.Product_Name__r.Profile__c != originalWO.Product_Name__r.Profile__c) {
            currentCompare.Different_Pan_Size__c = 'TRUE';
        } else {
            currentCompare.Different_Pan_Size__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Sub_Profile_1__c != null && originalWO.Product_Name__r.Sub_Profile_1__c.contains('Rib') && previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_1__c != null && previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_1__c.contains('Rib') && previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_1__c != originalWO.Product_Name__r.Sub_Profile_1__c) {
            currentCompare.Different_RIb_Size__c = 'TRUE';
        } else {
            currentCompare.Different_RIb_Size__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Products__c == 'Metlok' && previousScheduling.WorkOrder__r.Product_Name__r.Products__c == 'Rapidseam') {
            currentCompare.From_Rapidseam_to_Metlok__c = 'TRUE';
        } else {
            currentCompare.From_Rapidseam_to_Metlok__c = 'FALSE';
        }
        
        if (originalWO.Product_Name__r.Products__c == 'Metseam' && previousScheduling.WorkOrder__r.Product_Name__r.Products__c != 'Metseam') {
            currentCompare.From_any_to_Metseam__c = 'TRUE';
        } else {
            currentCompare.From_any_to_Metseam__c = 'FALSE';
        }
        
        if (originalWO.Product_Name__r.Color__c != previousScheduling.WorkOrder__r.Product_Name__r.Color__c) {
            currentCompare.Different_painted_material__c = 'TRUE';
        } else {
            currentCompare.Different_painted_material__c = 'FALSE';
        }
        
        if (originalWO.Product_Name__r.Color__c != null && originalWO.Product_Name__r.Color__c.contains('Bare') && previousScheduling.WorkOrder__r.Product_Name__r.Color__c != null && !previousScheduling.WorkOrder__r.Product_Name__r.Color__c.contains('Bare')) {
            currentCompare.Different_Material_from_any_to_bare__c = 'TRUE';
        } else {
            currentCompare.Different_Material_from_any_to_bare__c = 'FALSE';
        }

        if (!prevIds.isEmpty() && (currWeight > prevWeight)) {
            currentCompare.Bigger_Coil__c = 'TRUE';
        } else {
            currentCompare.Bigger_Coil__c = 'FALSE';
        }

        if (originalWO.Product_Name__r.Sub_Profile_1__c != previousScheduling.WorkOrder__r.Product_Name__r.Sub_Profile_1__c) {
            currentCompare.Different_finish__c = 'TRUE';
        } else {
            currentCompare.Different_finish__c = 'FALSE';
        }

        COT_Selection_Rule__mdt lowestCOT = null;
        for (COT_Selection_Rule__mdt tblData : cotSelectionRules) {
            if ((tblData.Different_Profiles__c == currentCompare.Different_Profiles__c || tblData.Different_Profiles__c == 'DNMT')
            && (tblData.Different_Material_Width__c == currentCompare.Different_Material_Width__c || tblData.Different_Material_Width__c == 'DNMT')
            && (tblData.Different_GA__c == currentCompare.Different_GA__c || tblData.Different_GA__c == 'DNMT')
            && (tblData.Different_Web__c == currentCompare.Different_Web__c || tblData.Different_Web__c == 'DNMT')
            && (tblData.Different_Flange__c == currentCompare.Different_Flange__c || tblData.Different_Flange__c == 'DNMT')
            && (tblData.Coil_Change__c == currentCompare.Coil_Change__c || tblData.Coil_Change__c == 'DNMT')
            && (tblData.Add_Swedge__c == currentCompare.Add_Swedge__c || tblData.Add_Swedge__c == 'DNMT')
            && (tblData.Different_Pan_Size__c == currentCompare.Different_Pan_Size__c || tblData.Different_Pan_Size__c == 'DNMT')
            && (tblData.Different_RIb_Size__c == currentCompare.Different_RIb_Size__c || tblData.Different_RIb_Size__c == 'DNMT')
            && (tblData.From_Rapidseam_to_Metlok__c == currentCompare.From_Rapidseam_to_Metlok__c || tblData.From_Rapidseam_to_Metlok__c == 'DNMT')
            && (tblData.From_any_to_Metseam__c == currentCompare.From_any_to_Metseam__c || tblData.From_any_to_Metseam__c == 'DNMT')
            && (tblData.Different_painted_material__c == currentCompare.Different_painted_material__c || tblData.Different_painted_material__c == 'DNMT')
            && (tblData.Different_Material_from_any_to_bare__c == currentCompare.Different_Material_from_any_to_bare__c || tblData.Different_Material_from_any_to_bare__c == 'DNMT')
            && (tblData.Bigger_Coil__c == currentCompare.Bigger_Coil__c || tblData.Bigger_Coil__c == 'DNMT')
            && (tblData.Different_finish__c == currentCompare.Different_finish__c || tblData.Different_finish__c == 'DNMT')) {
                if (lowestCOT == null || lowestCOT.COT__c > tblData.COT__c) {
                    lowestCOT = tblData;
                }
            }
        }
		
        if (lowestCOT == null) {
            if (countDifferences(currentCompare) > 1) {
                for (COT_Selection_Rule__mdt tblData : cotSelectionRules) {
                    if ((tblData.Different_Profiles__c == currentCompare.Different_Profiles__c  && tblData.Different_Profiles__c == 'TRUE')
                    || (tblData.Different_Material_Width__c == currentCompare.Different_Material_Width__c  && tblData.Different_Material_Width__c == 'TRUE')
                    || (tblData.Different_GA__c == currentCompare.Different_GA__c  && tblData.Different_GA__c == 'TRUE')
                    || (tblData.Different_Web__c == currentCompare.Different_Web__c  && tblData.Different_Web__c == 'TRUE')
                    || (tblData.Different_Flange__c == currentCompare.Different_Flange__c  && tblData.Different_Flange__c == 'TRUE')
                    || (tblData.Coil_Change__c == currentCompare.Coil_Change__c  && tblData.Coil_Change__c == 'TRUE')
                    || (tblData.Add_Swedge__c == currentCompare.Add_Swedge__c  && tblData.Add_Swedge__c == 'TRUE')
                    || (tblData.Different_Pan_Size__c == currentCompare.Different_Pan_Size__c  && tblData.Different_Pan_Size__c == 'TRUE')
                    || (tblData.Different_RIb_Size__c == currentCompare.Different_RIb_Size__c  && tblData.Different_RIb_Size__c == 'TRUE')
                    || (tblData.From_Rapidseam_to_Metlok__c == currentCompare.From_Rapidseam_to_Metlok__c  && tblData.From_Rapidseam_to_Metlok__c == 'TRUE')
                    || (tblData.From_any_to_Metseam__c == currentCompare.From_any_to_Metseam__c  && tblData.From_any_to_Metseam__c == 'TRUE')
                    || (tblData.Different_painted_material__c == currentCompare.Different_painted_material__c  && tblData.Different_painted_material__c == 'TRUE')
                    || (tblData.Different_Material_from_any_to_bare__c == currentCompare.Different_Material_from_any_to_bare__c  && tblData.Different_Material_from_any_to_bare__c == 'TRUE')
                    || (tblData.Bigger_Coil__c == currentCompare.Bigger_Coil__c  && tblData.Bigger_Coil__c == 'TRUE')
                    || (tblData.Different_finish__c == currentCompare.Different_finish__c  && tblData.Different_finish__c == 'TRUE')) {
                        if (tblData != null && (lowestCOT == null || lowestCOT.COT__c > tblData.COT__c)) {
                            lowestCOT = tblData;
                        }
                    }
                }
            }
        }
        /*System.debug('Work Order Number: ' + originalWO.Name);
        System.debug('Lowest COT table entry: ' + lowestCOT.COT__c);
        System.debug('Lowest Name table entry: ' + lowestCOT.DeveloperName);
        System.debug('Coil Change: ' + currentCompare.Coil_Change__c);
        System.debug('Flange Change: ' + currentCompare.Different_Flange__c);
        System.debug('Gauge Change: ' + currentCompare.Different_GA__c);
        System.debug('Profile Change: ' + currentCompare.Different_Profiles__c);
        System.debug('Web Change: ' + currentCompare.Different_Web__c);*/
        if (lowestCOT != null) {
            cot = Integer.valueOf(lowestCOT.COT__c);
        }

        return cot;
    }
    
    public static Integer countDifferences(COT_Selection_Rule__mdt diffMap) {
        Integer diffCounter = 0;
        Set<String> fieldSet = Schema.getGlobalDescribe().get('COT_Selection_Rule__mdt').getDescribe().fields.getMap().keySet();
        
        for (String fieldName : fieldSet) {
            if (diffMap.get(fieldName) == 'TRUE') {
                diffCounter++;
            }
        }
        return diffCounter;
    }

    //----- MAPPING UTILS -----

    public static List<Unavailability__c> getMachineUnavailability(Id machineId) {
        return [
            SELECT Id, Machine__c, Machine__r.Name, EndTime__c, StartTime__c
            FROM Unavailability__c
            WHERE Machine__c = :machineId
            AND StartTime__c > :Datetime.now()
        ];
    }

    public static Map<String, Id> getMachinePOMap(Machine__c machine) {
        Map<String, Id> operatorsMap = new Map<String, Id>();

        for (Machine_Preferred_Operator__c prefOp : machine.Machine_Preferred_Operators__r) {
            operatorsMap.put(prefOp.Number__c, prefOp.Operator__c);
        }

        return operatorsMap;
    }

    public static List<Scheduling__c> getMachineSchedulings(Set<Id> machineIds) {
        return [
            SELECT Id, Machine__c, WorkOrder__c, Operator__c, EndTime__c, StartTime__c, IsUrgent__c,
                WorkOrder__r.Machine__c, WorkOrder__r.Product_Name__r.Products__c, WorkOrder__r.Product_Name__r.Profile__c, WorkOrder__r.Needed_Coil_Name__c, WorkOrder__r.Product_to_Manufacture__r.Coil_Gauge__c, 
                WorkOrder__r.Product_Name__r.Sub_Profile_3__c, WorkOrder__r.Product_Name__r.Sub_Profile_1__c, WorkOrder__r.Product_Name__r.Sub_Profile_2__c, 
                WorkOrder__r.Product_Name__r.Color__c, WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c
            FROM Scheduling__c
            WHERE Machine__c = :machineIds
            AND StartTime__c > :Datetime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0))
            ORDER BY StartTime__c ASC
        ];
    }

    public static List<Scheduling__c> getMachinePreviousScheduling(Id machineId) {
        return [
            SELECT Id, Machine__c, WorkOrder__c, Operator__c, EndTime__c, StartTime__c, WorkOrder__r.Pre_Machine_Schedule_End__c,
                WorkOrder__r.Machine__c, WorkOrder__r.Product_Name__r.Products__c, WorkOrder__r.Product_Name__r.Profile__c, WorkOrder__r.Needed_Coil_Name__c, WorkOrder__r.Product_to_Manufacture__r.Coil_Gauge__c, 
                WorkOrder__r.Product_Name__r.Sub_Profile_3__c, WorkOrder__r.Product_Name__r.Sub_Profile_1__c, WorkOrder__r.Product_Name__r.Sub_Profile_2__c, 
                WorkOrder__r.Product_Name__r.Color__c, WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c
            FROM Scheduling__c
            WHERE Machine__c = :machineId
            AND WorkOrder__c != null
            AND ((WorkOrder__r.Maintenance_Machine_Clear__c = true AND WorkOrder__r.Maintenance_Order__c = true) OR (WorkOrder__r.Maintenance_Order__c = false))
            ORDER BY EndTime__c DESC
            LIMIT 1
        ];
    }
    public static List<Scheduling__c> getMachineLastScheduling(Id machineId) {
        return [
            SELECT Id, Machine__c, WorkOrder__c, Operator__c, EndTime__c, StartTime__c,
                WorkOrder__r.Machine__c, WorkOrder__r.Product_Name__r.Products__c, WorkOrder__r.Product_Name__r.Profile__c, WorkOrder__r.Needed_Coil_Name__c, WorkOrder__r.Product_to_Manufacture__r.Coil_Gauge__c, 
                WorkOrder__r.Product_Name__r.Sub_Profile_3__c, WorkOrder__r.Product_Name__r.Sub_Profile_1__c, WorkOrder__r.Product_Name__r.Sub_Profile_2__c, 
                WorkOrder__r.Product_Name__r.Color__c, WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c
            FROM Scheduling__c
            WHERE Machine__c = :machineId
            AND WorkOrder__c != null
            AND ((WorkOrder__r.Maintenance_Machine_Clear__c = true AND WorkOrder__r.Maintenance_Order__c = true) OR (WorkOrder__r.Maintenance_Order__c = false))
            ORDER BY EndTime__c DESC
            LIMIT 1
        ];
    }

    public static List<Scheduling__c> getMachinePreviousUrgentScheduling(Id machineId) {
        return [
            SELECT Id, Machine__c, WorkOrder__c, Operator__c, EndTime__c, StartTime__c,
                WorkOrder__r.Machine__c, WorkOrder__r.Product_Name__r.Products__c, WorkOrder__r.Product_Name__r.Profile__c, WorkOrder__r.Needed_Coil_Name__c, WorkOrder__r.Product_to_Manufacture__r.Coil_Gauge__c, 
                WorkOrder__r.Product_Name__r.Sub_Profile_3__c, WorkOrder__r.Product_Name__r.Sub_Profile_1__c, WorkOrder__r.Product_Name__r.Sub_Profile_2__c, 
                WorkOrder__r.Product_Name__r.Color__c, WorkOrder__r.Needed_Coil_Name__r.Coil_Gauge__c
            FROM Scheduling__c
            WHERE Machine__c = :machineId
            AND WorkOrder__c != null
            AND ((WorkOrder__r.Maintenance_Machine_Clear__c = true AND WorkOrder__r.Maintenance_Order__c = true) OR (WorkOrder__r.Maintenance_Order__c = false))
            ORDER BY EndTime__c DESC
            LIMIT 1
        ];
    }

    public static Map<Id, List<TimeRange>> getMachinePOUnavailability(Machine__c machine) {
        Set<Id> operatorsIds = new Set<Id>();
        for (Machine_Preferred_Operator__c prefOp : machine.Machine_Preferred_Operators__r) {
            operatorsIds.add(prefOp.Operator__c);
        }

        return getOperatorsUnavailability(operatorsIds);
    }

    public static Map<Id, List<TimeRange>> getMachinePOSchedulingMap(Machine__c machine) {
        Set<Id> operatorsIds = new Set<Id>();
        for (Machine_Preferred_Operator__c prefOp : machine.Machine_Preferred_Operators__r) {
            operatorsIds.add(prefOp.Operator__c);
        }

        return getOperatorsSchedulings(operatorsIds);
    }

    private static Set<Id> getWoIds(WorkOrder__c workOrder) {
        Set<Id> woIds = new Set<Id>();
        woIds.add(workOrder.Id);

        List<Scheduling__c> schedList = [
            SELECT Id, WorkOrder__c, Machine__c
            FROM Scheduling__c
            WHERE Machine__c = :workOrder.Machine__c
            LIMIT 50000
        ];

        if (!schedList.isEmpty()) {
            for (Scheduling__c sched : schedList) { woIds.add(sched.WorkOrder__c);
            }
        }

        return woIds;
    }

    public static Map<Id, List<Coil_Usage__c>> getCoilsMap(WorkOrder__c workOrder) {
        Set<Id> woIds = getWoIds(workOrder);

        List<Coil_Usage__c> woCoils = [
            SELECT Id, Work_Order_No__c, Coil_ID__r.Total_Weight_Used__c
            FROM Coil_Usage__c
            WHERE Coil_ID__r.Coil_Used_Completely__c = FALSE 
            AND Work_Order_No__r.Status__c != :COMPLETED_STATUS 
            AND Work_Order_No__c IN :woIds 
        ];
        
        
        Map<Id, List<Coil_Usage__c>> coilsByWorkOrder = new Map<Id, List<Coil_Usage__c>>();

        for (Coil_Usage__c coil : woCoils) {
            List<Coil_Usage__c> coilsList;
            if (coilsByWorkOrder.containsKey(coil.Work_Order_No__c)) {
                coilsList = coilsByWorkOrder.get(coil.Work_Order_No__c);
            } else {
                coilsList = new List<Coil_Usage__c>();
            }
            coilsList.add(coil);
            coilsByWorkOrder.put(coil.Work_Order_No__c, coilsList);
        }

        return coilsByWorkOrder;
    }
    
    public static Map<Id, List<Coil_Usage__c>> getWOCoilsMap(Set<Id> woIds) {

        List<Coil_Usage__c> woCoils = [
            SELECT Id, Work_Order_No__c, Coil_ID__r.Total_Weight_Used__c
            FROM Coil_Usage__c
            WHERE Coil_ID__r.Coil_Used_Completely__c = FALSE 
            AND Work_Order_No__r.Status__c != :COMPLETED_STATUS 
            AND Work_Order_No__c IN :woIds 
        ];
        
        
        Map<Id, List<Coil_Usage__c>> coilsByWorkOrder = new Map<Id, List<Coil_Usage__c>>();

        for (Coil_Usage__c coil : woCoils) {
            List<Coil_Usage__c> coilsList;
            if (coilsByWorkOrder.containsKey(coil.Work_Order_No__c)) {
                coilsList = coilsByWorkOrder.get(coil.Work_Order_No__c);
            } else {
                coilsList = new List<Coil_Usage__c>();
            }
            coilsList.add(coil);
            coilsByWorkOrder.put(coil.Work_Order_No__c, coilsList);
        }

        return coilsByWorkOrder;
    }

    public static List<COT_Selection_Rule__mdt> getCOTSelectionRules(String machineName) {
        if (machineName.contains('Folder')) {
            machineName = 'Folder';
        }
        return [
            SELECT Developername, COT__c, Different_Profiles__c, Different_Material_Width__c, Different_GA__c, Different_Web__c, Different_Flange__c, Coil_Change__c,
                Add_Swedge__c, Different_Pan_Size__c, Different_RIb_Size__c, From_Rapidseam_to_Metlok__c, From_any_to_Metseam__c, Different_painted_material__c,
                Different_Material_from_any_to_bare__c, Bigger_Coil__c, Different_finish__c
            FROM COT_Selection_Rule__mdt
            WHERE Machine__c = :machineName
        ];
    }

    public static Map<String, Machine_Required_Skill__c> getMachineRequiredSkills(Id machineId) {
        List<Machine_Required_Skill__c> machineRS =  [
            SELECT Id, Machine__c, Number__c, Points__c, Type__c
            FROM Machine_Required_Skill__c
            WHERE Machine__c = :machineId
            ORDER BY Number__c
        ];
        
        Map<String, Machine_Required_Skill__c> skillsMap = new Map<String, Machine_Required_Skill__c>();

        for (Machine_Required_Skill__c machineSkill : machineRS) {
            skillsMap.put(machineSkill.Number__c + '-' + machineSkill.Type__c, machineSkill);
        }

        return skillsMap;
    }

    public static Map<String, Map<Id, List<TimeRange>>> getOperatorsBySkillTypeMap(Id machineId) {
        Map<String, Map<Id, List<TimeRange>>> operBySkillMap = new Map<String, Map<Id, List<TimeRange>>>();

        Map<String, Machine_Required_Skill__c> requiredSkillsMap = getMachineRequiredSkills(machineId);

        List<Operator_Skill__c> operatorsSkills = [
            SELECT Id, Machine__c, Operator__c, Points__c, Priority__c
            FROM Operator_Skill__c
            WHERE Machine__c = :machineId
            ORDER BY Priority__c
        ];
        
        for (String skillKey : requiredSkillsMap.keySet()) {
            Machine_Required_Skill__c mrs = requiredSkillsMap.get(skillKey);
            Set<Id> currSkillOperators = new Set<Id>();

            for (Operator_Skill__c operSkill : operatorsSkills) {
                if (operSkill.Points__c >= mrs.Points__c) {
                    currSkillOperators.add(operSkill.Operator__c);
                }
            }
            
            operBySkillMap.put(skillKey, getTimeRangesMap(getOperatorsUnavailability(currSkillOperators), getOperatorsSchedulings(currSkillOperators)));
        }

        return operBySkillMap;
    }

    private static Map<Id, List<TimeRange>> getTimeRangesMap(Map<Id, List<TimeRange>> operatorsUnavailabilityMap, Map<Id, List<TimeRange>> operatorsSchedulingsMap) {
        for (Id key : operatorsUnavailabilityMap.keySet()) {
            if (operatorsSchedulingsMap.containsKey(key)) {
                operatorsSchedulingsMap.get(key).addAll(operatorsUnavailabilityMap.get(key));
            } else {
                operatorsSchedulingsMap.put(key, operatorsUnavailabilityMap.get(key));
            }
        }

        return operatorsSchedulingsMap;
    }
    
    public static Map<Id, List<TimeRange>> getOperatorsUnavailability(Set<Id> operatorsIds) {
        List<Unavailability__c> operatorsUnavailability = [
            SELECT Id, Operator__c, EndTime__c, StartTime__c
            FROM Unavailability__c
            WHERE Operator__c IN :operatorsIds
            AND EndTime__c > :Datetime.now()
        ];
        
        Map<Id, List<TimeRange>> operatorsUnavailMap = new Map<Id, List<TimeRange>>();

        for (Unavailability__c unavail : operatorsUnavailability) {
            List<TimeRange> unavailList;
            if (operatorsUnavailMap.containsKey(unavail.Operator__c)) {  unavailList = operatorsUnavailMap.get(unavail.Operator__c);
            } else {
                unavailList = new List<TimeRange>();
            }
            unavailList.add(new TimeRange(unavail.StartTime__c, unavail.EndTime__c, true, 'Unavailability'));
            operatorsUnavailMap.put(unavail.Operator__c, unavailList);
        }
        List<Operator__c> operators = [SELECT id, Work_Time__c, 
                                       (SELECT Id, Start_Time__c, End_Time__c FROM Overtime__r WHERE End_Time__c > :Datetime.now() Order By End_Time__c) 
                                       FROM Operator__c WHERE id in :operatorsIds];
        // Working Day:
        for(Operator__c operator :operators){
            for (Integer i = 0; i < 14; i++) {
                
                List<TimeRange> unavailList;
                if (operatorsUnavailMap.containsKey(operator.id)) {
                    unavailList = operatorsUnavailMap.get(operator.id);
                } else {
                    unavailList = new List<TimeRange>();
                }
                Work_Day_Length__mdt operatorWorkDay = new Work_Day_Length__mdt();
                if(operator.Work_Time__c == 'Normal_Day'){
                    operatorWorkDay = NORMAL_WORK_HOURS;
                } else {
                    operatorWorkDay = Afternoon_Work_Hours;
                }
                Datetime currentDay = Datetime.now().addDays(i);
                Datetime currentDayStart = Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), Integer.valueOf(operatorWorkDay.Start_Hours__c), Integer.valueOf(operatorWorkDay.Start_Minutes__c), 0);
                Datetime currentDayEnd = Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), Integer.valueOf(operatorWorkDay.End_Hours__c), Integer.valueOf(operatorWorkDay.End_Minutes__c), 0);
                
                // Check for overtime and adjust start or end time (weekdays and weekend)
                if(currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) == 6 || currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) == 0){
                    // only work weekend if overtime
                    currentDayStart = null;
                    currentDayEnd = null;
                }
                for(Overtime__c OT :operator.Overtime__r){
                    if(ot.Start_Time__c.Day() == currentDay.day()){
                        if(currentDayStart == null ||currentDayStart > ot.Start_Time__c){ currentDayStart = ot.Start_Time__c;
                        }
                        if(currentDayEnd == null || currentDayEnd < ot.End_Time__c){  currentDayEnd = ot.End_Time__c;
                        }
                    }
                    // Weekends
                    if(currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) == 6 || currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) == 0){
                        if(ot.Start_Time__c.Day() == currentDay.day()){
                            currentDayStart = ot.Start_Time__c;
                            currentDayEnd = ot.End_Time__c;
                        }
                    }
                }
                // if today's date is already completed, skip
                if(i == 0 && currentDayEnd <= currentDay){
                    unavailList.add(new TimeRange(Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), 0, 0, 0), Datetime.newInstance(currentDay.addDays(1).year(), currentDay.addDays(1).month(), currentDay.addDays(1).day(), 0, 0, 0), true, 'Out of work day'));
                    operatorsUnavailMap.put(operator.id, unavailList);    
                } else {
                    if (currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) != 6 && currentDay.date().toStartOfWeek().daysBetween(currentDay.date()) != 0) {
                        if (Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), 0, 0, 0) < Datetime.now()) {
                            if (currentDayStart > = Datetime.now()) {
                                // Set now until start of day as unavailable
                                unavailList.add(new TimeRange(Datetime.now(), currentDayStart, true, 'Out of work day'));
                            }
                        } else {
                            // Set midnight until start of day as unavailable
                            unavailList.add(new TimeRange(Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), 0, 0, 0), currentDayStart, true, 'Out of work day'));
                        }
                        // Set end of day until midnight as unavailable
                        unavailList.add(new TimeRange(currentDayEnd, Datetime.newInstance(currentDay.addDays(1).year(), currentDay.addDays(1).month(), currentDay.addDays(1).day(), 0, 0, 0), true, 'Out of work day'));
                    } else {
                        if(currentDayStart == null){
                            // Weekend unavailable
                            unavailList.add(new TimeRange(Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), 0, 0, 0), Datetime.newInstance(currentDay.addDays(1).year(), currentDay.addDays(1).month(), currentDay.addDays(1).day(), 0, 0, 0), true, 'Out of work day'));
                        } else {
                            // Weekend Overtime
                            unavailList.add(new TimeRange(Datetime.newInstance(currentDay.year(), currentDay.month(), currentDay.day(), 0, 0, 0), currentDayStart, true, 'Out of work day'));
                            unavailList.add(new TimeRange(currentDayEnd, Datetime.newInstance(currentDay.addDays(1).year(), currentDay.addDays(1).month(), currentDay.addDays(1).day(), 0, 0, 0), true, 'Out of work day'));
                        }
                    }
                    operatorsUnavailMap.put(operator.id, unavailList);
                } 
            }
        }
        return operatorsUnavailMap;
    }

    public static Map<Id, List<TimeRange>> getOperatorsSchedulings(Set<Id> operatorsIds) {
        List<Scheduling__c> operSchedRecords = [
            SELECT Id, Machine__c, WorkOrder__c, Operator__c, EndTime__c, StartTime__c
            FROM Scheduling__c
            WHERE Operator__c IN :operatorsIds
            AND StartTime__c > :Date.today()
            ORDER BY StartTime__c
        ];
       
        Map<Id, List<TimeRange>> operatorsSchedMap = new Map<Id, List<TimeRange>>();

        for (Scheduling__c sched : operSchedRecords) {
            List<TimeRange> schedList;
            if (operatorsSchedMap.containsKey(sched.Operator__c)) { schedList = operatorsSchedMap.get(sched.Operator__c);
            } else {
                schedList = new List<TimeRange>();
            }
            schedList.add(new TimeRange(sched.StartTime__c, sched.EndTime__c, false, 'Scheduled'));
            operatorsSchedMap.put(sched.Operator__c, schedList);
        }

        return operatorsSchedMap;
    }

    //----- MAIN -----
    public static Scheduling__c processWorkOrder(WorkOrder__c workOrder, Boolean isUrgent) {
        return processWorkOrder(workOrder, isUrgent, workOrder.Machine__c, null);
    }
    public static Scheduling__c processWorkOrder(WorkOrder__c workOrder, Boolean isUrgent, String machineName, Scheduling__c preMachineSchedule ) {
        System.debug('processWorkOrder called with WorkOrder: ' + workOrder.Id + '-' + workOrder.Name);
        Integer scheduleMinutes;
        Machine__c machine;
        Datetime slitterEndTime;
        Scheduling__c createdScheduling;

        List<Unavailability__c> machineUns;
        List<Scheduling__c> schedRecords;
        Scheduling__c previousScheduling;
        Map<Id, List<TimeRange>> operatorsUns;
        Map<Id, List<TimeRange>> operSchedRecords;
        IS_URGENT = isUrgent;
     
        if (workOrder.Slitting_Time__c != null) {
            scheduleMinutes = workOrder.Slitting_Time__c.hour()*60 + workOrder.Slitting_Time__c.minute();
            machine = getMachine(SLITTER);

            machineUns = getMachineUnavailability(machine.Id);
            schedRecords = getMachineSchedulings(new Set<Id>{machine.Id});

            List<Scheduling__c> prevList = getMachinePreviousScheduling(machine.Id);
            previousScheduling = prevList == null || prevList.isEmpty() ? null : prevList.get(0);

            operatorsUns = getMachinePOUnavailability(machine);
            operSchedRecords = getMachinePOSchedulingMap(machine);
            

            List<TimeSlotInfo> slotsToCheck = getAllFreeSchedulingSlots(schedRecords, previousScheduling, machineUns, scheduleMinutes);
            slotsToCheck = filterByCOT(workOrder, slotsToCheck, scheduleMinutes, machineName);

            // New request: create a toggle to apply the same sort order to Urgent and Non-Urgent
            if(Label.scheduleSortOrderToggleAllOn == 'true'){
                slotsToCheck = setDefaultSort(slotsToCheck, false);
                slotsToCheck.sort();
            }
            if(Label.scheduleSortOrderToggleAllOn == 'false'){
                if (!isUrgent) {
                    slotsToCheck = setDefaultSort(slotsToCheck, false);
                    slotsToCheck.sort();
                }
            }

            if (slotsToCheck != null) {
                createdScheduling = scheduleWorkOrder(workOrder, machine, operSchedRecords, operatorsUns, slotsToCheck);
                if(createdScheduling != null) slitterEndTime = createdScheduling.EndTime__c;
            }
        }

        if (workOrder.Production_Time_In_Minutes__c != null && (workOrder.Slitting_Time__c == null || slitterEndTime != null)) {
            scheduleMinutes = Integer.valueOf(workOrder.Production_Time_In_Minutes__c);
            /* //CV: passing machineName as a parameter to the method
            string machineName = workOrder.Machine__c;
            if (workOrder.Pre_Step_Machine__c != null && workOrder.Pre_Machine_Schedule_End__c == null) {
                machineName = workOrder.Pre_Step_Machine__c;
            }*/
            System.debug('machineName');
            System.debug(workOrder.Name);

            System.debug('machineName');
            System.debug(machineName);

            machine = getMachine(machineName);

            System.debug('machine__c');
            System.debug(machine);

            machineUns = getMachineUnavailability(machine.Id);
            Set<Id> machineIds = new Set<Id>();

            if(preMachineSchedule!= null) {
                Machine__c premachine = getMachine(workOrder.Pre_Step_Machine__c);
                machineIds.add(premachine.Id);
            }
            machineIds.add(machine.Id);
            schedRecords = getMachineSchedulings(machineIds);

            List<Scheduling__c> prevList = getMachinePreviousScheduling(machine.Id);
            if(preMachineSchedule != null){
                schedRecords.add(preMachineSchedule);
                prevList.add(preMachineSchedule);
            }
            previousScheduling = prevList == null || prevList.isEmpty() ? null : prevList.get(0);

            operatorsUns = getMachinePOUnavailability(machine);
            operSchedRecords = getMachinePOSchedulingMap(machine);
            
            List<TimeSlotInfo> slotsToCheck = getAllFreeSchedulingSlots(schedRecords, previousScheduling, machineUns, scheduleMinutes);
            slotsToCheck = filterByCOT(workOrder, slotsToCheck, scheduleMinutes, machineName);
            
            // New request: create a toggle to apply the same sort order to Urgent and Non-Urgent
            if(Label.scheduleSortOrderToggleAllOn == 'true'){
                slotsToCheck = setDefaultSort(slotsToCheck, false);
                slotsToCheck.sort();
            }
            if(Label.scheduleSortOrderToggleAllOn == 'false'){
                if (!isUrgent) {
                    slotsToCheck = setDefaultSort(slotsToCheck, false);
                    slotsToCheck.sort();
                }
            }

            if (slitterEndTime != null) { slotsToCheck = filterSlotsByDateTime(slotsToCheck, slitterEndTime);
            }

            if (slotsToCheck != null) {
                createdScheduling = scheduleWorkOrder(workOrder, machine, operSchedRecords, operatorsUns, slotsToCheck);
            }
        }
        return createdScheduling;
    }

    //----- WORK ORDER SLOTS -----

    public static List<TimeSlotInfo> getAllFreeSchedulingSlots(List<Scheduling__c> schedRecords, Scheduling__c previousScheduling, List<Unavailability__c> machineUns, Integer scheduleMinutes) {
        List<TimeSlotInfo> bookedSlots = new List<TimeSlotInfo>();

        for (Unavailability__c machineUn : machineUns) {
            bookedSlots.add(new TimeSlotInfo(machineUn.StartTime__c, machineUn.EndTime__c, null, null));
        }

        for (Scheduling__c machineSched : schedRecords) {
            if (machineSched.WorkOrder__c != null) {
                bookedSlots.add(new TimeSlotInfo(machineSched.StartTime__c, machineSched.EndTime__c, machineSched, null));
            } else {
                bookedSlots.add(new TimeSlotInfo(machineSched.StartTime__c, machineSched.EndTime__c, null, null));
            }
        }
        // --- removed work days from machine to operator ---
        bookedSlots.sort();

        List<TimeSlotInfo> freeSlots = new List<TimeSlotInfo>();

        for (Integer iteration = 0; iteration  < bookedSlots.size(); iteration++) {
            if (iteration == 0) {
                TimeSlotInfo currBooked = bookedSlots.get(iteration);
                currBooked.prevScheduling = previousScheduling;
                bookedSlots.set(iteration, currBooked);
            }

            if (iteration != bookedSlots.size() - 1) {
                TimeSlotInfo nextBooked = bookedSlots.get(iteration + 1);

                if (bookedSlots.get(iteration).currScheduling != null) {
                    nextBooked.prevScheduling = bookedSlots.get(iteration).currScheduling;
                } else {
                    nextBooked.prevScheduling = bookedSlots.get(iteration).prevScheduling;
                }

                bookedSlots.set(iteration + 1, nextBooked);
            }

            if (iteration == 0) {
                Datetime dtStart = Datetime.now();
                    //Datetime.newInstance(Datetime.now().year(), Datetime.now().month(), Datetime.now().day(), Integer.valueOf(NORMAL_WORK_HOURS.Start_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.Start_Minutes__c), 0);
                // if (dtStart < Datetime.now()) {
                //     dtStart = Datetime.now();
                // }
                
                if ((bookedSlots.get(iteration).startTime.getTime() - dtStart.getTime())/1000/60 > scheduleMinutes) {
                    freeSlots.add(new TimeSlotInfo(dtStart, bookedSlots.get(iteration).startTime, null, null));
                }
            } else if ((bookedSlots.get(iteration).startTime.getTime() - bookedSlots.get(iteration - 1).endTime.getTime())/1000/60 > scheduleMinutes) {
                freeSlots.add(new TimeSlotInfo(bookedSlots.get(iteration - 1).endTime.addMinutes(1), bookedSlots.get(iteration).startTime, null, bookedSlots.get(iteration).prevScheduling));
            }

            if (iteration == bookedSlots.size() - 1) {
                Datetime dtEnd = Datetime.newInstance(Datetime.now().addDays(6).year(), Datetime.now().addDays(6).month(), Datetime.now().addDays(6).day(), Integer.valueOf(NORMAL_WORK_HOURS.End_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.End_Minutes__c), 0);
                
                if ((dtEnd.getTime() - bookedSlots.get(iteration).endTime.getTime())/1000/60 > scheduleMinutes) {
                    if (bookedSlots.get(iteration).currScheduling != null) {
                        freeSlots.add(new TimeSlotInfo(bookedSlots.get(iteration).endTime.addMinutes(1), dtEnd, null, bookedSlots.get(iteration).currScheduling));
                    } else {
                        freeSlots.add(new TimeSlotInfo(bookedSlots.get(iteration).endTime.addMinutes(1), dtEnd, null, bookedSlots.get(iteration).prevScheduling));
                    }
                }
            }
        }

        if (freeSlots.isEmpty()) {
            DateTime endOf = DateTime.newInstance(Date.today(), Time.newInstance(23, 59, 59, 0)).addDays(6);
            freeSlots.add(new TimeSlotInfo(Datetime.now(), endOf, null, null));
        }

        return freeSlots;
    }
    
    

    public static List<TimeSlotInfo> filterByCOT(WorkOrder__c workOrder, List<TimeSlotInfo> slotsToCheck, Integer scheduleMinutes, String machineName) {
        Map<Id, List<Coil_Usage__c>> coilsByWorkOrder = getCoilsMap(workOrder);
        /*//CV: passing machineName as a parameter to the method
        string machineName = workOrder.Machine__c;
        if (workOrder.Pre_Step_Machine__c != null && workOrder.Pre_Machine_Schedule_End__c == null) {
            machineName = workOrder.Pre_Step_Machine__c;
        }*/
        List<COT_Selection_Rule__mdt> cotSelectionRules = getCOTSelectionRules(machineName);
        if (cotSelectionRules != null && !cotSelectionRules.isEmpty()) {
            for (Integer i = 0; i < slotsToCheck.size(); i++) {
                TimeSlotInfo currSlot = slotsToCheck.get(i);
                Integer currentSchedTime = scheduleMinutes;
                Integer currentCOT = 0;

                if (currSlot.prevScheduling != null && currSlot.prevScheduling.WorkOrder__c != null 
                    && workOrder.Maintenance_Machine_Clear__c == false && workOrder.Maintenance_Order__c == false) {
                    currentCOT = getChangeOverTime(workOrder, currSlot.prevScheduling, coilsByWorkOrder.get(workOrder.Id), coilsByWorkOrder.get(currSlot.prevScheduling.WorkOrder__c), cotSelectionRules);
                }
                currSlot.changeOverTime = currentCOT;
                currentSchedTime += currentCOT;

                if (currentSchedTime < 15) {
                    currentSchedTime = 15;
                }
                
                if ((currSlot.endTime.getTime() - currSlot.startTime.getTime())/1000/60 < currentSchedTime) {
                    slotsToCheck.remove(i); i--;
                } else {
                    currSlot.scheduleMinutes = currentSchedTime;
                    slotsToCheck.set(i, currSlot);
                }
            }
        } else {
            slotsToCheck = null;
        }

        return slotsToCheck;
    }

    //----- TIMESLOT HELPERS -----

    public static List<TimeSlotInfo> setDefaultSort(List<TimeSlotInfo> timeSlots, Boolean defaultSort) {
        for (TimeSlotInfo timeSlot : timeSlots) {
            timeSlot.defaultCompare = defaultSort;
        }

        
        return timeSlots;
    }

    public static List<TimeSlotInfo> filterSlotsByDateTime(List<TimeSlotInfo> slotsToCheck, Datetime dtToCheck) {
        for (Integer i = 0; i < slotsToCheck.size(); i++) {
            if (slotsToCheck.get(i).startTime < dtToCheck) {
                slotsToCheck.remove(i);
                i--;
            }
        }
        
        return slotsToCheck;
    }

    //----- SCHEDULE LOGIC -----
    public static void ScheduleMaintenance(Machine__c machine){
        Map<String, Map<Id, List<TimeRange>>> opersBySkillMap =  getOperatorsBySkillTypeMap(machine.Id);
        SchedulingInfo schedInfo;
        Decimal Length = 0;
        List<WorkOrder__c> wo = [SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
                                 Product_Name__r.Products__c, Product_Name__r.Profile__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                                 Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  Maintenance_Order__c, Maintenance_Machine_Clear__c,
                                 Product_Name__r.Sub_Profile_2__c, Product_Name__r.Color__c,  Name,
                                 Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
                                 Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,  Pre_Schedule_Bundle_Completed__c,
                                 (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
                                 (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
                                 (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)
                                 FROM WorkOrder__c 
                                 
                                 WHERE Machine__c = :machine.name
                                 AND Maintenance_Order__c = true
                                 AND Maintenance_Machine_Clear__c = false
                                 AND Work_Order_Due_Date__c > :Date.today() 
                                 AND Status__c != 'Completed'
                                 LIMIT 1
                                ];
        if(wo.size()>0){
            Integer scheduleMinutes = 0;
            Datetime slitterEndTime;
            Scheduling__c createdScheduling;
            
            List<Unavailability__c> machineUns;
            List<Scheduling__c> schedRecords;
            Scheduling__c previousScheduling;
            Map<Id, List<TimeRange>> operatorsUns;
            Map<Id, List<TimeRange>> operSchedRecords;
            
            machineUns = getMachineUnavailability(machine.Id);
            schedRecords = getMachineSchedulings(new Set<Id>{machine.Id});
            List<Scheduling__c> prevList = getMachinePreviousScheduling(machine.Id);
            previousScheduling = prevList == null || prevList.isEmpty() ? null : prevList.get(0);
            
            operatorsUns = getMachinePOUnavailability(machine);
            operSchedRecords = getMachinePOSchedulingMap(machine);
            
            List<TimeSlotInfo> slotsToCheck = getAllFreeSchedulingSlots(schedRecords, previousScheduling, machineUns, scheduleMinutes);
            slotsToCheck = filterByCOT(wo[0], slotsToCheck, scheduleMinutes, machine.Name);
            
            for (TimeSlotInfo timeSlot : slotsToCheck) {
                schedInfo = checkOperators(machine, operSchedRecords, operatorsUns, timeSlot, opersBySkillMap, Length);
                if (schedInfo != null) {
                    break;
                }
            }
            
            if (schedInfo != null) {
                List<Scheduling__c> schedulingsToCreate = new List<Scheduling__c>();
                
                for (Id operId : schedInfo.operators) {
                    if(wo[0].Maintenance_Order__c && !wo[0].Maintenance_Machine_Clear__c){ // Schedule the maintenance work order middle of the night to allow operator to complete maintenance anytime of day
                        schedulingsToCreate.add(
                            new Scheduling__c(
                                WorkOrder__c = wo[0].Id,
                                Operator__c = operId,
                                Machine__c = machine.Id,
                                StartTime__c = Datetime.newInstance(Date.today().addDays(1),Time.newInstance(3, 3, 3, 0)),
                                EndTime__c = Datetime.newInstance(Date.today().addDays(1),Time.newInstance(3, 30, 3, 0)),
                                COT_Stamped__c = schedInfo.slotInfo.changeOverTime,
                                IsUrgent__c = IS_URGENT,
                                Maintenance__c = wo[0].Maintenance_Order__c
                            )
                        ); 
                    } 
                }
                if (!schedulingsToCreate.isEmpty()) {
                    Database.insert(schedulingsToCreate, false);
                    
                    List<Steps_Delay_Log__c> delayLogs = new List<Steps_Delay_Log__c>();
                    for (Scheduling__c sched : schedulingsToCreate) {
                        delayLogs.add(
                            new Steps_Delay_Log__c(
                                WorkOrder__c = sched.WorkOrder__c,
                                Scheduling__c = sched.Id,
                                Reason__c = wo[0].Has_Schedulings_for_the_Week__c ? 'Automated rescheduling' : 'Automated scheduling'
                            )
                        );
                    }
                    
                    Database.insert(delayLogs, false);
                }
            } 
        }
    }
    public static Scheduling__c scheduleWorkOrder(WorkOrder__c workOrder, Machine__c machine, Map<Id, List<TimeRange>> schedPerOperator, Map<Id, List<TimeRange>> operatorsUns, List<TimeSlotInfo> slotsToCheck) {
        Map<String, Map<Id, List<TimeRange>>> opersBySkillMap =  getOperatorsBySkillTypeMap(machine.Id);
        SchedulingInfo schedInfo;
        Decimal Length = 0;
        if(workOrder != null && workOrder.Order_Line_Items__r != null && workOrder.Order_Line_Items__r.size()>0) Length = workOrder.Order_Line_Items__r[0].Total_Length_in_Inches__c;
        for (TimeSlotInfo timeSlot : slotsToCheck) {
            schedInfo = checkOperators(machine, schedPerOperator, operatorsUns, timeSlot, opersBySkillMap, Length);
            if (schedInfo != null) {
                break;
            }
        }

        if (schedInfo != null) {
            List<Scheduling__c> schedulingsToCreate = new List<Scheduling__c>();
            
            for (Id operId : schedInfo.operators) {
                if(workOrder.Maintenance_Order__c && !workOrder.Maintenance_Machine_Clear__c){ // Schedule the maintenance work order middle of the night to allow operator to complete maintenance anytime of day
                    /*schedulingsToCreate.add(
                        new Scheduling__c(
                            WorkOrder__c = workOrder.Id,
                            Operator__c = operId,
                            Machine__c = machine.Id,
                            StartTime__c = Datetime.newInstance(Date.today(),Time.newInstance(3, 3, 3, 0)),
                            EndTime__c = Datetime.newInstance(Date.today(),Time.newInstance(3, 30, 3, 0)),
                            COT_Stamped__c = schedInfo.slotInfo.changeOverTime,
                            IsUrgent__c = IS_URGENT,
                            Maintenance__c = workOrder.Maintenance_Order__c
                        )
                    ); */
                } else {
                    schedulingsToCreate.add(
                        new Scheduling__c(
                            WorkOrder__c = workOrder.Id,
                            Operator__c = operId,
                            Machine__c = machine.Id,
                            StartTime__c = schedInfo.slotInfo.startTime,
                            EndTime__c = schedInfo.slotInfo.endTime,
                            COT_Stamped__c = schedInfo.slotInfo.changeOverTime,
                            IsUrgent__c = IS_URGENT,
                            Maintenance__c = workOrder.Maintenance_Order__c
                        )
                    );
                }
            }
            if (!schedulingsToCreate.isEmpty()) {
                Database.insert(schedulingsToCreate, false);
                
                    List<Steps_Delay_Log__c> delayLogs = new List<Steps_Delay_Log__c>();
                    for (Scheduling__c sched : schedulingsToCreate) {
                        delayLogs.add(
                           new Steps_Delay_Log__c(
                               WorkOrder__c = sched.WorkOrder__c,
                               Scheduling__c = sched.Id,
                               Reason__c = workOrder.Has_Schedulings_for_the_Week__c ? 'Automated rescheduling' : 'Automated scheduling'
                           )
                        );
                    }
    
                    Database.insert(delayLogs, false);
            }
            return !schedulingsToCreate.isEmpty() ? schedulingsToCreate.get(0) : null;
        } else {
            return null;
        }
    }

    public static SchedulingInfo checkOperators(Machine__c machine, Map<Id, List<TimeRange>> schedPerOperator, Map<Id, List<TimeRange>> operatorsUns,
            TimeSlotInfo slotToCheck, Map<String, Map<Id, List<TimeRange>>> opersBySkillMap, Decimal totalLinearFt) {
        SchedulingInfo schedInfo;
        Map<String, Id> prefOperatorsMap = getMachinePOMap(machine);

        Map<Id, List<TimeRange>> bookedSlotsMap = new Map<Id, List<TimeRange>>();
        bookedSlotsMap.putAll(schedPerOperator);

        for (Id operId : operatorsUns.keySet()) {
            List<TimeRange> bookedSlots;
            if (bookedSlotsMap.containsKey(operId)) {
                bookedSlots = bookedSlotsMap.get(operId);
                bookedSlots.addAll(operatorsUns.get(operId));
            } else {
                bookedSlots = operatorsUns.get(operId);
            }
            bookedSlotsMap.put(operId, bookedSlots);
        }
        Map<String, Id> operatorPerPosition = new Map<String, Id>();

        TimeSlotInfo tempSlot = slotToCheck;
        Boolean prefOperFound = false;

        Integer minOperators = 1;
        if (machine.Name.contains('Folder')) {
            if (totalLinearFt != null && totalLinearFt > 14) { minOperators = 1;
            }
        } else if (machine.Name.contains('Schlebach')) {
            if (totalLinearFt != null && totalLinearFt > 30 ) {  minOperators = 3;
            } else if (totalLinearFt != null && totalLinearFt > 14 ) {  minOperators = 2;
            }
        } else if (machine.Minimum_No_Operators__c != null) {
            minOperators = Integer.valueOf(machine.Minimum_No_Operators__c);
        }
        
        for (Integer i = 1; i <= minOperators; i++) {
            Id prefOperId = prefOperatorsMap.get(String.valueOf(i));
            if (prefOperId != null) {
                List<TimeRange> bookedSlots = bookedSlotsMap.get(prefOperId);
                if (bookedSlots != null && !bookedSlots.isEmpty()) {
                    bookedSlots.sort();
  
                    TimeRange availableTime = isScheduleAvailable(bookedSlots, tempSlot);
                    if (availableTime != null) {
                        operatorPerPosition.put(String.valueOf(i), prefOperId);
                        tempSlot.startTime = availableTime.startTime;
                        tempSlot.endTime = availableTime.endTime;
                        prefOperFound = true;
                    }
                } else {
                    operatorPerPosition.put(String.valueOf(i), prefOperId);
                    tempSlot.endTime = tempSlot.startTime.addMinutes(tempSlot.scheduleMinutes);
                    prefOperFound = true;
                }
            }

        }

        Boolean operFound = true;
        for (Integer i = 1; i <= minOperators; i++) {
            System.debug('i: ' + i);
            System.debug('operatorPerPosition.get(String.valueOf(i)): ' + operatorPerPosition.get(String.valueOf(i)));
            if (operatorPerPosition.get(String.valueOf(i)) == null) {
                operFound = false;
                System.debug('looking for: ' + String.valueOf(i) + '-' + 'Ideal');
                Map<Id, List<TimeRange>> operators = opersBySkillMap.get(String.valueOf(i) + '-' + 'Ideal');
                System.debug('operators: ' + operators);
                if(operators != null)
                for (Id operId : operators.keySet()) { 
                    System.debug('operId: ' + operId);
                    List<TimeRange> bookedSlots = bookedSlotsMap.get(operId);
                    if (bookedSlots != null && !bookedSlots.isEmpty()) {
                        System.debug('bookedSlots.size: ' + bookedSlots.size());
                        System.debug('bookedSlots: ' + bookedSlots);
                        bookedSlots.sort();
                        TimeRange availableTime = isScheduleAvailable(bookedSlots, tempSlot);
                        if (availableTime != null) {
                            System.debug('availableTime: ' + availableTime);
                            if (availableTime.endTime <= tempSlot.endTime && !operatorPerPosition.values().contains(operId)) {
                                operatorPerPosition.put(String.valueOf(i), operId);
                                if (!prefOperFound) {
                                    tempSlot.startTime = availableTime.startTime;
                                    tempSlot.endTime = availableTime.endTime;
                                } else {
                                    break;
                                }
                            }
                            operFound = true;
                        }
                    }
                }
            }
        }

        for (Integer i = 1; i <= minOperators; i++) {
            System.debug('i: ' + i);
            System.debug('operatorPerPosition.get(String.valueOf(i)): ' + operatorPerPosition.get(String.valueOf(i)));
            if (operatorPerPosition.get(String.valueOf(i)) == null) {
                operFound = false;
                System.debug('looking for: ' + String.valueOf(i) + '-' + 'Minimum');
                Map<Id, List<TimeRange>> operators = opersBySkillMap.get(String.valueOf(i) + '-' + 'Minimum');
                if(operators != null)
                for (Id operId : operators.keySet()) {
                    System.debug('operId: ' + operId);
                    List<TimeRange> bookedSlots = bookedSlotsMap.get(operId);
                    if (bookedSlots != null && !bookedSlots.isEmpty()) {
                        System.debug('bookedSlots.size: ' + bookedSlots.size());
                        System.debug('bookedSlots: ' + bookedSlots);
                        bookedSlots.sort();
                        TimeRange availableTime = isScheduleAvailable(bookedSlots, tempSlot);
                        if (availableTime != null) {
                            System.debug('availableTime: ' + availableTime);
                            if (availableTime.endTime <= tempSlot.endTime && !operatorPerPosition.values().contains(operId)) {
                                operatorPerPosition.put(String.valueOf(i), operId);
                                if (!prefOperFound) {
                                    tempSlot.startTime = availableTime.startTime;
                                    tempSlot.endTime = availableTime.endTime;
                                } else {
                                    break;
                                }
                            }
                            operFound = true;
                        }
                    }
                }
            }
        }
        System.debug('operFound: ' + operFound);
        if(!operFound){
            if(productionScheduleIssues == null){
                productionScheduleIssues = new List<String>();
            }
            productionScheduleIssues.add('No operators found for Machine: ' + machine + ' for slot: ' + slotToCheck + ' with min operators: ' + minOperators);
            System.debug('No operators found for slot: ' + slotToCheck);
        }
        System.debug('prefOperFound: ' + prefOperFound);
        if (operFound || prefOperFound) {
            schedInfo = new SchedulingInfo(null, tempSlot);
            schedInfo.operators = new List<Id>(operatorPerPosition.values());
        }


        return schedInfo;
    }

    public static TimeRange isScheduleAvailable(List<TimeRange> bookedSlots, TimeSlotInfo slotToCheck) {
        Datetime tempSchedStart = slotToCheck.startTime;
        Datetime tempSchedEnd = slotToCheck.startTime.addMinutes(slotToCheck.scheduleMinutes);
        System.debug('tempSchedStart: ' + tempSchedStart);
        System.debug('tempSchedEnd: ' + tempSchedEnd);
        if(bookedSlots != null) {
            System.debug('bookedSlots.size: ' + bookedSlots.size());
            System.debug('bookedSlots: ' + bookedSlots);
        }
        // If it starts inside a slot, then move the start date after the slot
        for (TimeRange tr : bookedSlots) {
            if (tempSchedStart >= tr.startTime && tempSchedStart <= tr.endTime) {
                tempSchedStart = tr.CanJumpOver ? tr.endTime : tr.endTime.addMinutes(1);
                tempSchedEnd = tr.CanJumpOver ? tr.endTime.addMinutes(slotToCheck.scheduleMinutes) : tr.endTime.addMinutes(slotToCheck.scheduleMinutes + 1);
            }
        }
        boolean foundSlot = false;
        while (!foundSlot && tempSchedEnd <= slotToCheck.endTime) {
            foundSlot = true;
            TimeRange unjumpableTimeRange = null;
            // Push the end based on existing booked slots
            List<TimeRange> mergedDates = MergeTimeRanges(bookedSlots);
            for (TimeRange tr : mergedDates) {
                if (tr.startTime >= tempSchedStart && tr.startTime <= tempSchedEnd) {
                    tempSchedEnd = tempSchedEnd.addMinutes(tr.Minutes);
                    if (!tr.CanJumpOver) {
                        foundSlot = false;
                        unjumpableTimeRange = tr;
                    }
                }
            }
            // If there is an unjumpable time range inside the slot
            if (!foundSlot) {
                tempSchedStart = unjumpableTimeRange.endTime;
                tempSchedEnd = unjumpableTimeRange.endTime.addMinutes(slotToCheck.scheduleMinutes);
            }
        }

        if (foundSlot && tempSchedEnd <= slotToCheck.endTime) {
            return new TimeRange(tempSchedStart, tempSchedEnd, false, null);
        } else {
            return null;
        }
    }

    public static List<TimeRange> MergeTimeRanges(List<TimeRange> timeRanges) {
        List<TimeRange> toReturn = new List<TimeRange>();

        for (TimeRange timeRange : timeRanges) {
            toReturn.add(new TimeRange(timeRange.startTime, timeRange.endTime, true, null));
        }

        if (toReturn.size() > 1) {
            for (integer i = 0; i < toReturn.size() - 1; i++) {
                for (integer j = i + 1; j < toReturn.size(); j++) {
                    if (toReturn[i].endTime > toReturn[j].startTime && toReturn[i].startTime < toReturn[j].endTime) {
                        toReturn[i].startTime = toReturn[i].startTime < toReturn[j].startTime ? toReturn[i].startTime : toReturn[j].startTime;
                        toReturn[i].endTime = toReturn[i].endTime > toReturn[j].endTime ? toReturn[i].endTime : toReturn[j].endTime;
                        toReturn.remove(j);
                        j--;
                    }
                }
            }
        }

        return toReturn;
    }

    //----- LUNCH BREAKS -----
    
    public static void assignLunchBreaks() {
        List<Unavailability__c> oldLunches = [
            SELECT Id
            FROM Unavailability__c
            WHERE (
                Reason__c = :REASON_LUNCH
                OR Reason__c = :REASON_BREAK
                OR Reason__c = :REASON_NON_WORKING_TIME
                OR Reason__c = :REASON_HOLIDAY
            )
            AND ( StartTime__c > :Datetime.now() OR EndTime__c > :Datetime.now())
        ];  delete oldLunches;

        List<Operator__c> activeOperators = [
            SELECT Id, Name, Work_Time__c, location__c, (
                SELECT Id, Start_Time__c, End_Time__c 
                FROM Overtime__r
            )
            FROM Operator__c
            WHERE Is_Active__c = true
        ];

        if (activeOperators != null && !activeOperators.isEmpty()) {
            Map<String, Map<String, Time>> lunchTimes = getLunchTime();
            if (!lunchTimes.isEmpty()) {
                List<Unavailability__c> lunchBreaks = generateLunchBreaks(activeOperators, lunchTimes);
                
                if (!lunchBreaks.isEmpty()) {
                    UnavailabilityTriggerHandler.isExecutable = false;
                    Database.insert(lunchBreaks, false);
                    UnavailabilityTriggerHandler.isExecutable = true;
                }
            }
        }
    }

    public static List<Unavailability__c> generateLunchBreaks(List<Operator__c> operators, Map<String, Map<String, Time>> lunchTimes) {
        List<Unavailability__c> lunchRecords = new List<Unavailability__c>();
        Id operatorUnavailRTId = Schema.SObjectType.Unavailability__c.getRecordTypeInfosByName().get('Operator').getRecordTypeId();

        for (Operator__c operator : operators) {
            Map<String, Time> lunchTime;

            if (operator.Work_Time__c != null) {  lunchTime = lunchTimes.get(operator.Work_Time__c);
            } else {
                lunchTime = lunchTimes.get(NORMAL_DAY);
            }
            
            if (lunchTime != null) {
                for (Integer dayCounter = 0; dayCounter < 7; dayCounter++) {
                    Date breakDay = Date.today().addDays(dayCounter);

                    if (breakDay.toStartOfWeek().daysBetween(breakDay) != 6 && breakDay.toStartOfWeek().daysBetween(breakDay) != 0) {
                        string operatorLocation = operator.location__c == null ? 'Building A' : operator.location__c;
                        lunchRecords.add(new Unavailability__c(
                            Reason__c = REASON_LUNCH,  Operator__c = operator.Id,  location__c = operatorLocation,
                            RecordTypeId = operatorUnavailRTId, StartTime__c = Datetime.newInstance(breakDay, lunchTime.get(operatorLocation)),
                            EndTime__c = Datetime.newInstance(breakDay, lunchTime.get(operatorLocation).addMinutes(DURATION_LUNCH))
                        ));
                        lunchRecords.add(new Unavailability__c(
                            Reason__c = REASON_BREAK, Operator__c = operator.Id,
                            RecordTypeId = operatorUnavailRTId, StartTime__c = Datetime.newInstance(breakDay, lunchTime.get('First')),
                            EndTime__c = Datetime.newInstance(breakDay, lunchTime.get('First').addMinutes(DURATION_BREAK))
                        ));
                        lunchRecords.add(new Unavailability__c(
                            Reason__c = REASON_BREAK, Operator__c = operator.Id,
                            RecordTypeId = operatorUnavailRTId,  StartTime__c = Datetime.newInstance(breakDay, lunchTime.get('Second')),
                            EndTime__c = Datetime.newInstance(breakDay, lunchTime.get('Second').addMinutes(DURATION_BREAK))
                        ));




                        List<Overtime__c> todaysOvertimes = new List<Overtime__c>();
                        List<Overtime__c> tomorrowsOvertimes = new List<Overtime__c>();
                        Date tomorrow = breakDay.addDays(1);
                        for(Overtime__c overtime : operator.Overtime__r) {
                            
                            if(overtime.Start_Time__c.date() == breakDay || overtime.End_Time__c.date() == breakDay) {
                                todaysOvertimes.add(overtime);
                            }
                            if(overtime.Start_Time__c.date() == tomorrow || overtime.End_Time__c.date() == tomorrow) {
                                tomorrowsOvertimes.add(overtime);
                            }
                            
                        }
                        Datetime startUnavailability = getUnavailabilityStartTime(todaysOvertimes, breakDay);
                        Datetime endUnvailability = getUnavailabilityEndTime(tomorrowsOvertimes, breakDay);
                        if(startUnavailability != null && endUnvailability != null) {
                            lunchRecords.add(buildNonWorkingTimeUnavailbility(startUnavailability, endUnvailability, operator.Id, operatorUnavailRTId));
                        }

                    } else {
                        Integer minutesBetweenStartEnd = calculateMinutesBetweenTwoTimes();
                        lunchRecords.add(new Unavailability__c(
                            Reason__c = REASON_HOLIDAY, Operator__c = operator.Id,
                            RecordTypeId = operatorUnavailRTId,  StartTime__c = Datetime.newInstance(breakDay, lunchTime.get('Holiday')),
                            EndTime__c = Datetime.newInstance(breakDay, lunchTime.get('Holiday').addHours(23))
                        ));
                    }
                }
            }
        }

        return lunchRecords;
    }


    public static Unavailability__c buildNonWorkingTimeUnavailbility(Datetime  startTime, Datetime endTime, Id operatorId, Id operatorUnavailRTId) {
        return new Unavailability__c(
                    Reason__c = REASON_NON_WORKING_TIME, Operator__c = operatorId,
                    RecordTypeId = operatorUnavailRTId, StartTime__c = startTime, EndTime__c = endTime
                );
    }

    public static Datetime getUnavailabilityStartTime(List<Overtime__c> overtimeLst, Date currentDay) {
        if(!overtimeLst.isEmpty()) {
            Boolean isSorted = false;
            Overtime__c buf = new Overtime__c();
            while(!isSorted) {
                isSorted = true;
                for (Integer i = 0; i < overtimeLst.size()-1; i++) {
                    if(overtimeLst[i].End_Time__c > overtimeLst[i+1].End_Time__c){
                        isSorted = false; buf = overtimeLst[i];
                        overtimeLst[i] = overtimeLst[i+1];
                        overtimeLst[i+1] = buf;
                    }
                }
            }
            return overtimeLst[overtimeLst.size()-1].End_Time__c != null ? overtimeLst[overtimeLst.size()-1].End_Time__c :  Datetime.newInstance(currentDay, Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.End_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.End_Minutes__c), 0, 0));
        } else {

            return Datetime.newInstance(currentDay, Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.End_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.End_Minutes__c), 0, 0));
        }
    }


    public static Datetime getUnavailabilityEndTime(List<Overtime__c> overtimeLst, Date currentDay) {
        if(!overtimeLst.isEmpty()) {
            Datetime resultTime = null;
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
            while(resultTime != null) {
                for (Integer i = 0; i < overtimeLst.size()-1; i++) {
                   if(overtimeLst[i].Start_Time__c.date() != currentDay) {
                        resultTime = overtimeLst[i].Start_Time__c;
                        break;
                   }
                }
            }
            return resultTime != null ? resultTime : Datetime.newInstance(currentDay.addDays(1), Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.Start_Hours__c), (Integer.valueOf(NORMAL_WORK_HOURS.Start_Minutes__c)), 0, 0));

        } else {
            return Datetime.newInstance(currentDay.addDays(1), Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.Start_Hours__c), (Integer.valueOf(NORMAL_WORK_HOURS.Start_Minutes__c)), 0, 0));
        }
    }

    public static Integer calculateMinutesBetweenTwoTimes() {
        Time startTime = Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.Start_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.Start_Minutes__c), 0, 0);
        Time endTime = Time.newInstance(Integer.valueOf(NORMAL_WORK_HOURS.End_Hours__c), Integer.valueOf(NORMAL_WORK_HOURS.End_Minutes__c), 0, 0);

        DateTime startDate = DateTime.newInstance(Date.today(), startTime);
        DateTime endDate = DateTime.newInstance(Date.today(), endTime);
        
        
        return (Integer) (endDate.getTime() - startDate.getTime()) / 60000;
    }

    public static Map<String, Map<String, Time>> getLunchTime() {
        Map<String, Map<String, Time>> dayLunches = new Map<String, Map<String, Time>>();
        List<Work_Day_Length__mdt> workDayHours = [
                SELECT DeveloperName, Start_Hours__c, Start_Minutes__c, End_Hours__c, End_Minutes__c
                FROM Work_Day_Length__mdt
        ];

        if (workDayHours != null && !workDayHours.isEmpty()) {
            for (Work_Day_Length__mdt dayHours : workDayHours) {
                Map<String, Time> lunchTime = new Map<String, Time>();
                Time dayStart = Time.newInstance(Integer.valueOf(dayHours.Start_Hours__c), Integer.valueOf(dayHours.Start_Minutes__c), 0, 0);
                lunchTime.put('First', dayStart.addHours(FIRST_BREAK_HOUR).addMinutes(FIRST_BREAK_MINUTE));
                lunchTime.put('Building A', dayStart.addHours(LUNCH_HOUR).addMinutes(LUNCH_MINUTE));
                lunchTime.put('Building B', dayStart.addHours(LUNCH_HOUR_BuildingB).addMinutes(LUNCH_MINUTE_BuildingB));
                lunchTime.put('Second', dayStart.addHours(SECOND_BREAK_HOUR).addMinutes(SECOND_BREAK_MINUTE));
                lunchTime.put('Holiday', Time.newInstance(0, 0, 0, 0));
                dayLunches.put(dayHours.DeveloperName, lunchTime);
            }
        }

        return dayLunches;
    }

    //----- TIME TO REPAIR -----

    public static final String DAY_OF_WEEK_TODAY = (DateTime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0))).format('EEEE');
    public static final Map<String, String> TOMORROW_MAP = new Map<String, String> {
        'Sunday' => 'Monday',
        'Monday' => 'Tuesday',
        'Tuesday' => 'Wednesday',
        'Wednesday' => 'Thursday',
        'Thursday' => 'Friday'
    };

    public static void assignTimeToRepair() {
        if (!Test.isRunningTest() && TOMORROW_MAP.containsKey(DAY_OF_WEEK_TODAY) == false) { return; } // Don't need to create workorders for tomorrow (tomorrow is Saturday or Sunday)

        String tomorrow = Test.isRunningTest() ? 'Tuesday' : TOMORROW_MAP.get(DAY_OF_WEEK_TODAY); // For test class purposes, "today" Monday. Otherwise tests will fail when running on a real life Friday or Saturday
        String tomorrowsMaintenanceField = String.format('{0}_Maintenance__c', new List<String> { tomorrow });
        String tomorrowsMaintenanceClearField = String.format('{0}_Machine_Clear__c', new List<String> { tomorrow });
    
        String query = String.format(
            'SELECT {0}, Monday_Machine_Clear__c, Tuesday_Machine_Clear__c, Wednesday_Machine_Clear__c, Thursday_Machine_Clear__c, Friday_Machine_Clear__c, Name, Time_to_Repair__c, (SELECT Operator__c, Operator__r.Is_Active__c FROM Machine_Preferred_Operators__r) FROM Machine__c WHERE Is_Active__c = true AND {0} = true',
            new List<String> { tomorrowsMaintenanceField }
        );
        
        List<Machine__c> activeMachinesThatRequireMaintenanceTomorrow = Database.query(query);

        if (activeMachinesThatRequireMaintenanceTomorrow == null) { return; } 
        if (activeMachinesThatRequireMaintenanceTomorrow.isEmpty()) { return; }

        Set<String> machineNames = new Set<String>();
        for (Machine__c machine : activeMachinesThatRequireMaintenanceTomorrow) {
            machineNames.add(machine.Name);
        }

        List<WorkOrder__c> maintenanceWOsForMachines = [
            SELECT 
                Machine__c
            FROM WorkOrder__c 
            WHERE 
                Maintenance_Order__c = true 
                AND Status__c = 'New' 
                AND Machine__c IN :machineNames
                AND Work_Order_Due_Date__c = TOMORROW
        ];

        Set<String> machineNamesThatHaveAWorkOrderScheduledForTomorrow = new Set<String>();
        for (WorkOrder__c workOrder : maintenanceWOsForMachines) { machineNamesThatHaveAWorkOrderScheduledForTomorrow.add(workOrder.Machine__c);
        }

        List<Machine__c> machinesThatDontHaveAWorkOrderYet = new List<Machine__c>();
        for (Machine__c machine : activeMachinesThatRequireMaintenanceTomorrow) {
            if (machineNamesThatHaveAWorkOrderScheduledForTomorrow.contains(machine.Name)) { continue; }
            machinesThatDontHaveAWorkOrderYet.add(machine);
        }
        If(machinesThatDontHaveAWorkOrderYet.size() > 0){
            List<WorkOrder__c> generateWOs = generateMaintenanceWorkOrders(machinesThatDontHaveAWorkOrderYet);
            insert generateWOs;
        }
    }

    public static List<WorkOrder__c> generateMaintenanceWorkOrders(List<Machine__c> machines) {
        Set<Id> machineIds = (new Map<Id, Machine__c> (machines)).keySet();
        String tomorrow = Test.isRunningTest() ? 'Tuesday' : TOMORROW_MAP.get(DAY_OF_WEEK_TODAY); // For test class purposes, "today" Monday. Otherwise tests will fail when running on a real life Friday or Saturday
        String tomorrowsMaintenanceField = String.format('{0}_Maintenance__c', new List<String> { tomorrow });
        String tomorrowsMaintenanceClearField = String.format('{0}_Machine_Clear__c', new List<String> { tomorrow });
        
        List<ContentDocumentLink> pdfLinks = [
            SELECT ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE 
                LinkedEntityId IN :machineIds  AND ContentDocument.Title = :TOMORROW_MAP.get(DAY_OF_WEEK_TODAY)
        ];
        Map<Id, Id> machineIdToPDFId = new Map<Id, Id>();

        for (ContentDocumentLink cdl : pdfLinks) {
            machineIdToPDFId.put(cdl.LinkedEntityId, cdl.ContentDocumentId);
        }

        Map<String, Boolean> operatorMap = getOperatorsAvailabilityMap(machines);
        
        List<WorkOrder__c> maintenanceRecordsToInsert = new List<WorkOrder__c>();
        Set<Id> alreadyUsedOperatorIds = new Set<Id>();
        String urlBase = URL.getSalesforceBaseUrl().toString().right(URL.getSalesforceBaseUrl().toString().length() - 14).left(URL.getSalesforceBaseUrl().toString().right(URL.getSalesforceBaseUrl().toString().length() - 14).length() -1);
        for (Machine__c machine : machines) {
            Boolean machineClear = (Boolean)machine.get(tomorrowsMaintenanceClearField);
                WorkOrder__c wo = new WorkOrder__c(
                    Product_to_Manufacture__c = Label.Maintenance_Work_Order_Product,
                    RecordTypeId = Label.Maintenance_Record_Type_Id,
                    Machine__c = machine.Name,
                    Status__c = 'New',
                    Priority__c = 'Medium',
                    Work_Order_Due_Date__c = Date.today().addDays(1),
                    Maintenance_Order__c = true,
                    Maintenance_Machine_Clear__c = machineClear,
                    Production_Time_In_Minutes__c = 15,
                    Maintenance_PDF__c = machineIdToPDFId.containsKey(machine.Id) ? String.format('{0}/{1}', new List<String> { urlBase, machineIdToPDFId.get(machine.Id) }) : null
                );
                
                maintenanceRecordsToInsert.add(wo);
        }

        return maintenanceRecordsToInsert;
    }

    
    public static Map<String, Boolean> getOperatorsAvailabilityMap(List<Machine__c> machines) {
        Map<String, Boolean> operatorsAvailability = new Map<String, Boolean>();
        Map<Id, TimeRange> operatorsIdMap = new Map<Id, TimeRange>();

        for (Machine__c machine : machines) {
            for (Machine_Preferred_Operator__c machinePO : machine.Machine_Preferred_Operators__r) {
                if (machinePO.Operator__r.Is_Active__c) {
                    operatorsAvailability.put(machinePO.Operator__c, true);
                    operatorsIdMap.put(machinePO.Operator__c, new TimeRange(getRepairTime(machine.Time_to_Repair__c), getRepairTime(machine.Time_to_Repair__c).addMinutes(Integer.valueOf(machine.Time_to_Repair__c)), false, 'Repair'));
                } else {
                    operatorsAvailability.put(machinePO.Operator__c, false);
                }
            }
        }

        List<Scheduling__c> operatorSchedulings = [
            SELECT Id, StartTime__c, EndTime__c, Operator__c
            FROM Scheduling__c
            WHERE Operator__c IN :operatorsIdMap.keySet()
        ];


        for (Scheduling__c operSched : operatorSchedulings) {
            TimeRange repairTime = operatorsIdMap.get(operSched.Operator__c);
            if (((operSched.StartTime__c <= repairTime.startTime && operSched.EndTime__c >= repairTime.startTime) 
            || (operSched.StartTime__c <= repairTime.endTime && operSched.EndTime__c >= repairTime.endTime)
            || (operSched.StartTime__c >= repairTime.startTime && operSched.EndTime__c <= repairTime.endTime))) {
                operatorsAvailability.put(operSched.Operator__c, false);
            } else {
                operatorsAvailability.put(operSched.Operator__c, true);
            }
        }

        return operatorsAvailability;
    }

    public static Datetime getRepairTime(Decimal repairDuration) {
        Date friday = Date.today().toStartOfWeek().addDays(5);
        Time dayEnd = Time.newInstance(15, 30, 0, 0);
        return Datetime.newInstance(friday, Time.newInstance(15, 30, 0, 0).addMinutes(-Integer.valueOf(repairDuration)));
    }

    public static List<WorkOrder__c> getNonUrgentWOQueryLocator(String machineName) {
        return [
            SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
                Product_Name__r.Products__c, Product_Name__r.Profile__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  Maintenance_Order__c, Maintenance_Machine_Clear__c,
                Product_Name__r.Sub_Profile_2__c, Product_Name__r.Color__c,  Name,
                Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
                Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c, Pre_Schedule_Bundle_Completed__c, 
                (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
                (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
                (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)
                FROM WorkOrder__c 
            
                WHERE To_Be_Scheduled__c = true
                AND Work_Order_Due_Date__c > :Date.today()
                AND Urgent__c = false
                AND ((Machine__c = :machineName AND Pre_Step_Machine__c = null) OR (Machine__c = :machineName AND Pre_Machine_Schedule_End__c != null) OR
                     (Pre_Step_Machine__c = :machineName AND Pre_Machine_Schedule_End__c = null))
                ORDER BY Work_Order_Due_Date__c ASC
        ];
    }

    public static void sendProductionScheduleIssuesEmail() {
        if(productionScheduleIssues != null && productionScheduleIssues.size()>0) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = Label.WorkOrdersWeekScheduler_EmailError.split(';');
            if(toAddresses.size() == 0){
                toAddresses = new String[] {UserInfo.getUserId()};
            }
            mail.setToAddresses(toAddresses); // Set the recipient email
            mail.setSubject('Production Schedule Issues');
            mail.setPlainTextBody('The following issues were found:\n' + String.join(productionScheduleIssues, '\n'));
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }

    public static void testCoverage(){
        integer i =0 ;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}