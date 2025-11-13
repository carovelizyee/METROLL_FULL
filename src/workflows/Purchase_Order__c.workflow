<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Change_PO_Status_Cancelled</fullName>
        <description>Changes PO status to cancelled if all order lines are marked returned</description>
        <field>PO_Status__c</field>
        <literalValue>Cancelled</literalValue>
        <name>Change PO Status Cancelled</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Copy_Vendor_Payment_Terms_to_PO</fullName>
        <description>Sets Vendor Account Payment terms</description>
        <field>PO_Terms__c</field>
        <formula>TEXT( Vendor_Account_Name__r.Terms__c )</formula>
        <name>Copy Vendor Payment Terms to PO</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Populate_Metroll_PO_Address</fullName>
        <field>Ship_To__c</field>
        <formula>&quot;Metroll&quot; &amp; BR() &amp;
&quot;15435 Arrow Route, Building A&quot; &amp; BR() &amp;
&quot;Fontana, CA 92335&quot; &amp; BR() &amp;
&quot;Phone: (909)823-7663&quot; &amp; BR() &amp;
&quot;Fax: (909)693-5153&quot;</formula>
        <name>Populate Metroll PO Address</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Set_Vendor_Billing_Address</fullName>
        <field>Vendor_Address__c</field>
        <formula>Vendor_Account_Name__r.BillingStreet &amp; BR() &amp;
Vendor_Account_Name__r.BillingCity &amp; &quot;, &quot; &amp;  Vendor_Account_Name__r.BillingState  &amp; &quot; &quot; &amp; Vendor_Account_Name__r.BillingPostalCode</formula>
        <name>Set Vendor Billing Address</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Date_Closed</fullName>
        <description>Set date closed when purchase order recevied</description>
        <field>Date_Closed__c</field>
        <formula>TODAY()</formula>
        <name>Update Date Closed</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_PO_Status</fullName>
        <description>Change PO status to Received</description>
        <field>PO_Status__c</field>
        <literalValue>Received</literalValue>
        <name>Update PO Status</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Updated_Metroll_PO_Number_with_AutoNumbe</fullName>
        <description>Updates Metroll PO Number when record created with auto number in Salesforce</description>
        <field>Name</field>
        <formula>Purchase_Order_Num__c</formula>
        <name>Updated Metroll PO Number with AutoNumbe</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Cancel Purchase Order</fullName>
        <actions>
            <name>Change_PO_Status_Cancelled</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Cancel purchase order if all PO lines are returned</description>
        <formula>AND( count_all_po_line_status__c &gt; 0,  count_returned_po_lines__c =  count_all_po_line_status__c )</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Close Product PO</fullName>
        <actions>
            <name>Update_Date_Closed</name>
            <type>FieldUpdate</type>
        </actions>
        <actions>
            <name>Update_PO_Status</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Closes purchase order if all PRODUCT PO lines are received and/or returned</description>
        <formula>AND (  count_all_product_POline_status__c &gt; 0,  count_received_productPO_lines__c +  count_returned_productPO_lines__c =  count_all_product_POline_status__c )</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Close Purchase Order</fullName>
        <actions>
            <name>Update_Date_Closed</name>
            <type>FieldUpdate</type>
        </actions>
        <actions>
            <name>Update_PO_Status</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Closes purchase order if all PO lines are received and/or returned</description>
        <formula>AND( count_all_po_line_status__c &gt; 0,  count_received_po_lines__c +  count_returned_po_lines__c =  count_all_po_line_status__c )</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>Purchase order created</fullName>
        <actions>
            <name>Updated_Metroll_PO_Number_with_AutoNumbe</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Purchase_Order__c.Use_QB_Generated_PO_Number__c</field>
            <operation>equals</operation>
            <value>False</value>
        </criteriaItems>
        <description>Created for P2 - Generate Auto Numbers and Populate Name field</description>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>Vendor Account is selected for PO</fullName>
        <actions>
            <name>Populate_Metroll_PO_Address</name>
            <type>FieldUpdate</type>
        </actions>
        <actions>
            <name>Set_Vendor_Billing_Address</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Set Vendor Address</description>
        <formula>AND(  ISNULL(Vendor_Account_Name__c) = False,
 Custom_Cloned__c = False )</formula>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
