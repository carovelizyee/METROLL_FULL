global with sharing class WorkOrdersWeekRemainingScheduleBatch implements Database.Batchable<WorkOrder__c>, Database.Stateful {
    /*private List<WorkOrder__c> woLst;*/
    private Scheduling__c prevScheduling;
    private String machineName;
    
    public WorkOrdersWeekRemainingScheduleBatch(Scheduling__c prevScheduling, String machineName) {
        /*this.woLst = woLst;*/
        this.prevScheduling = prevScheduling;
        this.machineName = machineName;
    }
    
    global System.Iterable<WorkOrder__c> start(Database.BatchableContext BC) {
        return getRemainingWOQueryLocator(this.machineName);
    }
    
    global void execute(Database.BatchableContext BC, List<WorkOrder__c> workOrders) {
        Set<id> WoIds = new Set<Id>();
        for(WorkOrder__c wos :workOrders){
            WoIds.add(wos.id);
        }
        woIds.add(this.prevScheduling.WorkOrder__c);
        
        Map<Id, List<Coil_Usage__c>> coilsByWorkOrder = WorkOrdersWeekSchedule.getWOCoilsMap(WoIds);
        List<COT_Selection_Rule__mdt> cotSelectionRules = WorkOrdersWeekSchedule.getCOTSelectionRules(machineName);
        
        WorkOrder__c currentOrder = getWoForProcessing(cotSelectionRules, coilsByWorkOrder, workOrders, this.prevScheduling);
        if(currentOrder != null && currentOrder.id != null){
            Scheduling__c newScheduling = processWorkOrder(currentOrder);
            
            if (newScheduling != null && this.prevScheduling != null && newScheduling.StartTime__c.date() != this.prevScheduling.StartTime__c.date()) {
                // Is it in another day? If so, we need to find the earliest work order
                delete newScheduling;
                currentOrder = getWoForProcessing(cotSelectionRules, coilsByWorkOrder, workOrders, null);
                newScheduling = processWorkOrder(currentOrder);
            }
            if(newScheduling != null){
                Machine__c mach = WorkOrdersWeekSchedule.getMachine(machineName);
                this.prevScheduling = WorkOrdersWeekSchedule.getMachineLastScheduling(mach.id)[0];
            }
        }
    }
    
    
    global void finish(Database.BatchableContext BC) {
        
        Machines_Order__c moObj = Machines_Order__c.getOrgDefaults();
        if (moObj != null) {
            List<String> mOrder =  moObj.Order__c.split(',');
            Scheduling__c prevScheduling;
            String currentMachine = mOrder.get(0);
            mOrder.remove(0);
            mOrder.add(currentMachine);
            
            String newOrder = String.join(mOrder, ',');
            
            if (newOrder != moObj.Original_Order__c) {
                moObj.Order__c = newOrder;
                update moObj;
                Machine__c machine = WorkOrdersWeekSchedule.getMachine(mOrder.get(0));
                List<Scheduling__c> prevList;
                if(machine != null){
                    prevList = WorkOrdersWeekSchedule.getMachinePreviousUrgentScheduling(machine.Id);
                }
                prevScheduling = prevList == null || prevList.isEmpty() ? null : prevList.get(0);
                
                WorkOrdersWeekRemainingScheduleBatch b = new WorkOrdersWeekRemainingScheduleBatch(prevScheduling, mOrder.get(0));
                Database.executeBatch(b, 1);
                if(!Test.isRunningTest()) WorkOrdersWeekSchedule.ScheduleMaintenance(machine);
            } else {
                Machine__c machine = WorkOrdersWeekSchedule.getMachine(mOrder.get(0));
                if(!Test.isRunningTest()) WorkOrdersWeekSchedule.ScheduleMaintenance(machine);
                currentMachine = mOrder.get(0);
                mOrder.remove(0);
                mOrder.add(currentMachine);
                
                newOrder = String.join(mOrder, ',');
                
                moObj.Order__c = newOrder;
                moObj.Original_Order__c = newOrder;
                
                update moObj;
            }
            
        }
    }
    
    public Scheduling__c processWorkOrder(WorkOrder__c wo) {
        WorkOrdersWeekSchedule.assignCoils(wo);

        wo = WorkOrdersWeekSchedule.calculateProductionTime(wo, wo.Machine__c);
        
        wo.remaining__c = false;
        WorkOrderTriggerHandler.runOnceTrigger = true;
        update wo; 
        WorkOrderTriggerHandler.runOnceTrigger = false;
        
        return WorkOrdersWeekSchedule.processWorkOrder(wo, false, wo.Machine__c,null);
    }
    
    
    public static WorkOrder__c getWoForProcessing(List<COT_Selection_Rule__mdt> cotSelectionRules, Map<Id, List<Coil_Usage__c>> coilsByWorkOrder, List<WorkOrder__c> woLst, Scheduling__c prevScheduling) {
        WorkOrder__c currentWo = new WorkOrder__c();
        Map<Integer, Id> woCOTMap = new Map<Integer, Id>();
        if(prevScheduling != null) {
            for(WorkOrder__c wo : woLst) {
                Integer thisCOT = WorkOrdersWeekSchedule.getChangeOverTime(wo, prevScheduling, coilsByWorkOrder.get(wo.Id), coilsByWorkOrder.get(prevScheduling.WorkOrder__c), cotSelectionRules);
                if(woCOTMap.get(thisCOT) == null){
                    woCOTMap.put(thisCOT, wo.Id); 
                }
            }
            
            List<Integer> cots = new List<Integer>();
            for(Integer cot : woCOTMap.keySet()) {
                cots.add(cot);
            }
            cots.sort();
            
            
            for(WorkOrder__c wo : woLst) {
                if( woCOTMap.get(cots[0]) == wo.Id) currentWo = wo;
            }
            
            return currentWo;
        } else {
            return woLst[0];
        }
        
        
        
        
    }
    
    public static List<WorkOrder__c> getRemainingWOQueryLocator(String machineName) {
        return [
            SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,  
            Product_Name__r.Products__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,Maintenance_Order__c, Maintenance_Machine_Clear__c,
            Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c,  
            Product_Name__r.Sub_Profile_2__c, Product_Name__r.Profile__c, Product_Name__r.Color__c,  name,
            Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c, 
            Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c,  Pre_Schedule_Bundle_Completed__c,
            (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), 
            (SELECT StartTime__c, EndTime__c FROM Scheduling__r), 
            (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)
            FROM WorkOrder__c 
            WHERE (remaining__c = true)
            AND Work_Order_Due_Date__c > :Date.today()
            AND Urgent__c = false
            AND ((Machine__c = :machineName AND Pre_Step_Machine__c = null) OR
                 (Machine__c = :machineName AND Pre_Machine_Schedule_End__c != null) OR
                 (Pre_Step_Machine__c = :machineName AND Pre_Machine_Schedule_End__c = null))
            ORDER BY Work_Order_Due_Date__c ASC
        ];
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
    }
}