/**
 * Created by cveli on 7/16/2025.
 */

public class productionScheduleWith2PartWO implements Queueable  {
    public class MyException extends Exception {}
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    public Id workOrderId;

    // Constructor to accept the variable
    public productionScheduleWith2PartWO(Id workOrderId) {
        this.workOrderId = workOrderId;
    }

    public void execute(QueueableContext  sc) {
        createProductionSchedule();
    }

    public void createProductionSchedule() {

        WorkOrder__c wo = [
                SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c, To_Be_Scheduled__c, Has_Schedulings_for_the_Week__c, Production_Time_In_Minutes__c, Slitting_Time__c, Work_Order_Total_Linear_Ft__c,
                        Product_Name__r.Products__c, Product_Name__r.Profile__c, Needed_Coil_Name__c, Needed_Coil_Name__r.Coil_Width__c, Bundles__c, Needed_Coil_Name__r.Coil_Gauge__c,
                        Product_to_Manufacture__r.Coil_Gauge__c, Product_Name__r.Sub_Profile_3__c, Product_Name__r.Sub_Profile_1__c, RecordTypeId, Maintenance_Order__c, Maintenance_Machine_Clear__c,
                        Product_Name__r.Sub_Profile_2__c, Product_Name__r.Color__c, Name, Total_Linear_Ft_used__c, Operator_Printed__c, IsMachineSettled__c, Override_Status_On_Hol__c,
                        Work_Order_Due_Date__c, Product_Name__r.Family, Is_this_a_Trim_Work_Order__c, Product_Name__c, Product_to_Manufacture__c,
                        Product_to_Manufacture__r.Product_Catalog_Name__c, Product_to_Manufacture__r.Product_Catalog_Name__r.Raw_Material_Assigned__c, Pre_Schedule_Bundle_Completed__c, (SELECT Num_Qty_of_Pieces__c, Punch__c, Total_Length_in_Inches__c, Number_of_Bends__c FROM Order_Line_Items__r), (SELECT StartTime__c, EndTime__c FROM Scheduling__r), (SELECT Coil_ID__r.Total_Linear_Ft_Remaining__c, Coil_ID__r.Coil_Used_Completely__c, Linear_Feet_Used__c, Linear_Feet_Scrapped__c FROM Coil_Usages__r)
                FROM WorkOrder__c
                WHERE Id = :workOrderId
        ];

        System.debug('WorkOrdersWeekScheduleBatch.processWorkOrder work order ID: ' + wo.Id);
        wo.To_Be_Scheduled__c = false;
        try{
            try {

                WorkOrdersWeekSchedule.assignCoils(wo);

                if (wo.Override_Status_On_Hol__c == false) {
                    wo.Status__c = 'New';
                    if (wo.RecordTypeId == Manufactured && (WO.Total_Linear_Ft_used__c > 0 || wo.Operator_Printed__c || wo.IsMachineSettled__c)) {
                        wo.Status__c = 'In Progress';
                    }
                }
                //update wo;

                //TODO: new logic for 2-part WO scheduling
                Boolean is2PartWO = String.isNotBlank(wo.Pre_Step_Machine__c);
                Scheduling__c preMachineSchedule;
                //Schedule the WO if it is NOT a 2-part WO
                // or
                // if it is a 2-part WO schedule the first part if it not scheduled yet or finished
                if (is2PartWO == true) {
                    if (wo.Pre_Machine_Schedule_End__c == null ||
                            (wo.Pre_Machine_Schedule_End__c != null && wo.Pre_Schedule_Bundle_Completed__c == false)) {
                        wo = WorkOrdersWeekSchedule.calculateProductionTime(wo, wo.Pre_Step_Machine__c);
                        preMachineSchedule = WorkOrdersWeekSchedule.processWorkOrder(wo, false, wo.Pre_Step_Machine__c, null);
                        if (preMachineSchedule != null) {
                            if (is2PartWO ) {
                                wo.Pre_Machine_Schedule_End__c = preMachineSchedule.EndTime__c;
                            }
                        }
                    }
                }
                System.debug('Pre-machine schedule end time: ' + wo.Pre_Machine_Schedule_End__c);
                wo = WorkOrdersWeekSchedule.calculateProductionTime(wo, wo.Machine__c);

                Scheduling__c sch = WorkOrdersWeekSchedule.processWorkOrder(wo, false, wo.Machine__c, preMachineSchedule);
                System.debug(sch);

            }
            catch (Exception e){
                System.debug('Error processing work order: ' + e.getMessage());
                throw new MyException('Error processing work order: ' + e.getMessage());
            }
        }
        finally {
            //we need that the field To_Be_Scheduled__c is false, so we can run the next batch
            update wo;
            productionScheduleBatch b = new productionScheduleBatch();
            Database.executeBatch(b, 1);
        }

    }



}