global class ScheduleUserBatches implements Schedulable

{

     global void execute(SchedulableContext sc)

     {

       CheckLoginsBatch b = new CheckLoginsBatch();
       database.executeBatch(b);
       StampLoginBatch b2 = new StampLoginBatch();
       database.executeBatch(b2);

     }

}