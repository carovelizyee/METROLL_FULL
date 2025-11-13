<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Entire_Sales_Order_Complete</fullName>
        <description>Entire Sales Order Complete</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Coil_ID_Print_Out</template>
    </alerts>
    <fieldUpdates>
        <fullName>Change_work_order_status_to_Ready_to_Shi</fullName>
        <description>Changes work order status to Ready to Ship</description>
        <field>Status</field>
        <literalValue>Ready to Ship</literalValue>
        <name>Change work order status to Ready to Shi</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Copy_work_order_instructions</fullName>
        <field>Work_Order_Instructions__c</field>
        <formula>CO_Line_Item_No__r.Work_Order_Instructions__c</formula>
        <name>Copy work order instructions</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>true</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Insert_Date_Completed</fullName>
        <description>Insert date completed when order status changes to Ready to Complete</description>
        <field>Date_Completed__c</field>
        <formula>TODAY()</formula>
        <name>Insert Date Completed</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
</Workflow>
