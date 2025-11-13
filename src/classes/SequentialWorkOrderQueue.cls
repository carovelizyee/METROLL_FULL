/**
 * Created by cveli on 7/18/2025.
 */

public class SequentialWorkOrderQueue implements Queueable {
    private List<Id> workOrderIds;
    private Integer index;
    public SequentialWorkOrderQueue(List<Id> workOrderIds, Integer index) {
        this.workOrderIds = workOrderIds;
        this.index = index;
    }
    public void execute(QueueableContext context) {
        if (index < workOrderIds.size()) {
            System.enqueueJob(new productionScheduleWith2PartWO(workOrderIds[index]));
            if (index + 1 < workOrderIds.size()) {
                System.enqueueJob(new SequentialWorkOrderQueue(workOrderIds, index + 1));
            }
        }
    }
}