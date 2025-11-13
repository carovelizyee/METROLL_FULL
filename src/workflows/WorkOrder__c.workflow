<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>New_Work_Order_Created</fullName>
        <description>New Work Order Created</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/New_Work_Order_Created</template>
    </alerts>
    <alerts>
        <fullName>Work_Order_Completed</fullName>
        <description>Work Order Completed</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Work_Order_Complete</template>
    </alerts>
    <alerts>
        <fullName>Work_Order_Created_with_Insufficient_Inventory</fullName>
        <description>Work Order Created with Insufficient Inventory</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Work_Order_with_Insufficent_Inventory</template>
    </alerts>
    <alerts>
        <fullName>Work_Order_Inventory_Hold</fullName>
        <description>Work Order Inventory Hold</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/WorkOrder_with_Insufficent_Inventory</template>
    </alerts>
    <alerts>
        <fullName>Work_Order_Ready_To_Review</fullName>
        <description>Work Order Ready To Review</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Work_Order_Ready_to_Review</template>
    </alerts>
    <fieldUpdates>
        <fullName>Calculate_Work_Order_Total_LF_for_SK</fullName>
        <field>Work_Order_Total_Linear_Ft__c</field>
        <formula>Product_to_Manufacture__r.LF_Per_Fixed_Length_Piece__c *  sk_Qty_to_Make__c</formula>
        <name>Calculate Work Order Total LF for SK</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Change_WO_Status_Review</fullName>
        <field>Status__c</field>
        <literalValue>Ready to Review</literalValue>
        <name>Change WO Status Review</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>WO_Date_completed</fullName>
        <description>Populate date completed to today when work order status changes to completed</description>
        <field>Date_Completed__c</field>
        <formula>TODAY()</formula>
        <name>WO Date completed</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>New Work Order Created</fullName>
        <actions>
            <name>New_Work_Order_Created</name>
            <type>Alert</type>
        </actions>
        <active>false</active>
        <criteriaItems>
            <field>WorkOrder__c.Status__c</field>
            <operation>equals</operation>
            <value>New</value>
        </criteriaItems>
        <description>New Work Order Created</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
    <rules>
        <fullName>WO Created with Insufficient Inventory</fullName>
        <actions>
            <name>Work_Order_Created_with_Insufficient_Inventory</name>
            <type>Alert</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>WorkOrder__c.RecordTypeId</field>
            <operation>equals</operation>
            <value>Manufactured</value>
        </criteriaItems>
        <criteriaItems>
            <field>WorkOrder__c.Total_LF_Raw_Mat_Coil_Require_Formula__c</field>
            <operation>lessThan</operation>
            <value>500</value>
        </criteriaItems>
        <criteriaItems>
            <field>WorkOrder__c.Status__c</field>
            <operation>equals</operation>
            <value>Inventory Hold</value>
        </criteriaItems>
        <description>For manufactured work order</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Work Order Complete</fullName>
        <actions>
            <name>Work_Order_Completed</name>
            <type>Alert</type>
        </actions>
        <active>false</active>
        <criteriaItems>
            <field>WorkOrder__c.Status__c</field>
            <operation>equals</operation>
            <value>Completed</value>
        </criteriaItems>
        <description>Notification when a work order is marked complete.</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Work Order Ready to Review</fullName>
        <actions>
            <name>Work_Order_Ready_To_Review</name>
            <type>Alert</type>
        </actions>
        <active>false</active>
        <criteriaItems>
            <field>WorkOrder__c.Status__c</field>
            <operation>equals</operation>
            <value>Ready to Review</value>
        </criteriaItems>
        <description>Work Order Ready to Review</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Work order LF equal or greater to</fullName>
        <actions>
            <name>Change_WO_Status_Review</name>
            <type>FieldUpdate</type>
        </actions>
        <active>false</active>
        <description>Evaulates if coil usage total linear feet used equals or greater than estimated work order total</description>
        <formula>Total_Linear_Ft_used__c &gt;=  Work_Order_Total_Linear_Ft__c</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Work order status changed to complete</fullName>
        <actions>
            <name>WO_Date_completed</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>WorkOrder__c.Status__c</field>
            <operation>equals</operation>
            <value>Completed</value>
        </criteriaItems>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>WorkOrder - Manufactured SK</fullName>
        <actions>
            <name>Calculate_Work_Order_Total_LF_for_SK</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>WorkOrder__c.RecordTypeId</field>
            <operation>equals</operation>
            <value>Stock Keeping</value>
        </criteriaItems>
        <description>Run this rule to update the total LF qty based on # of pieces and fixed LF value</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
