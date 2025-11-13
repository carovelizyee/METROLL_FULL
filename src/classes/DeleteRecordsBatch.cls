/**
 * Created by cveli on 3/11/2025.
 */

public class DeleteRecordsBatch implements Database.Batchable<SObject>, Schedulable {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id FROM Attachment ORDER BY BodyLength DESC
        LIMIT 20000  ]);
    }

    public void execute(Database.BatchableContext bc, List<Attachment> scope) {
        delete scope;
    }

    public void finish(Database.BatchableContext bc) {
        // Optionally, you can add logic to notify when the batch job is finished
    }

    public void execute(SchedulableContext sc) {
        DeleteRecordsBatch batch = new DeleteRecordsBatch();
        Database.executeBatch(batch, 200);
    }
}