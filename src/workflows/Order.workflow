<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Sales_Order_is_complete</fullName>
        <description>Sales Order is complete</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Sales_Order_Completed_Letterhead</template>
    </alerts>
    <alerts>
        <fullName>Survey_Email_on_Delivered_Orders</fullName>
        <description>Survey Email on Delivered Orders</description>
        <protected>false</protected>
        <recipients>
            <field>Order_Contact__c</field>
            <type>contactLookup</type>
        </recipients>
        <senderAddress>sales@fontana.metroll.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>Order/Order_Survey_How_did_we_do</template>
    </alerts>
    <fieldUpdates>
        <fullName>Populate_Order_PO_Duplicate_Field</fullName>
        <field>Customer_PO_Duplicate_Test__c</field>
        <formula>Account.Name &amp; &quot;-&quot; &amp;  OrderReferenceNumber</formula>
        <name>Populate Order PO Duplicate Field</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Set_Order_Status_to_Completed</fullName>
        <description>Sets Order Status field to completed</description>
        <field>Status</field>
        <literalValue>Completed</literalValue>
        <name>Set Order Status to Completed</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Check if order status can be completed</fullName>
        <actions>
            <name>Set_Order_Status_to_Completed</name>
            <type>FieldUpdate</type>
        </actions>
        <active>false</active>
        <description>Count Formula fields must equal each other to indicate all order lines that require a work order are completed</description>
        <formula>AND( count_OLI_WORequired__c &gt; 0, count_OLI_WORequired__c  =  count_OLI_WOConsideredCompleted__c )</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
        <workflowTimeTriggers>
            <actions>
                <name>Set_Order_Status_to_Completed</name>
                <type>FieldUpdate</type>
            </actions>
            <timeLength>1</timeLength>
            <workflowTimeTriggerUnit>Hours</workflowTimeTriggerUnit>
        </workflowTimeTriggers>
    </rules>
    <rules>
        <fullName>Order - Test for Duplicate Customer PO</fullName>
        <actions>
            <name>Populate_Order_PO_Duplicate_Field</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Test for duplicate customer reference numbers</description>
        <formula>AND( ISBLANK( OrderReferenceNumber )= FALSE, OR( ISBLANK( OrderReferenceNumber )= FALSE, ISBLANK( Customer_PO_Duplicate_Test__c ), ISCHANGED(  AccountId  ), ISCHANGED( OrderReferenceNumber ) ) )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>Send Email when Sales Order Completed</fullName>
        <actions>
            <name>Sales_Order_is_complete</name>
            <type>Alert</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Order.Status</field>
            <operation>equals</operation>
            <value>Completed</value>
        </criteriaItems>
        <description>When status changes to complete, send notification email</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
</Workflow>
