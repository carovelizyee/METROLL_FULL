<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>OLI_Disclosure</fullName>
        <field>Disclosure__c</field>
        <formula>ProductID__r.Disclosure__c</formula>
        <name>OLI Disclosure</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Set_Today_s_TimeDate</fullName>
        <field>X0_line_item_approved__c</field>
        <formula>NOW()</formula>
        <name>Set Today&apos;s TimeDate</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Non_QTY_OLI_description</fullName>
        <description>Update line description that have lenght dimensions and pieces</description>
        <field>Order_Line_Description__c</field>
        <formula>ProductID__r.Description &amp; BR() &amp;
&quot;Number of Pieces: &quot; &amp; TEXT( Num_Qty_of_Pieces__c ) &amp; BR() &amp;
&quot;Length Dimensions: &quot; &amp; Length_Dimensions__c &amp; BR() &amp;
&quot;Length in Inches: &quot; &amp; TEXT( Total_Length_in_Inches__c ) &amp; BR() &amp;
if(ISPICKVAL(Flat_or_Striated__c,&quot;&quot;), &quot;&quot;,&quot;Flat Or Striated: &quot; &amp; TEXT( Flat_or_Striated__c) &amp; BR()) &amp;
if(ISPICKVAL(ProductID__r.Profile__c,&quot;&quot;), &quot;&quot;, TEXT( ProductID__r.Profile__c) &amp; BR()) &amp;

if(ISPICKVAL(ProductID__r.Sub_Profile_1__c,&quot;&quot;), &quot;&quot;, TEXT( ProductID__r.Sub_Profile_1__c) &amp; BR()) &amp;
 IF(ISBLANK(Roof_Pitch__c), &quot;&quot;,&quot;(Roof Pitch: &quot; &amp; Roof_Pitch__c + &quot;)&quot; &amp; BR()) &amp;
 IF(ISBLANK(Piece_Mark__c),&quot;&quot;,&quot;*** PIECE MARK: &quot; &amp; Piece_Mark__c+ &quot; ***&quot;) &amp; br() &amp;
IF(NOT(Top_Sheet_Requested__c), &quot;&quot;,&quot;*** FULL TOP COVER SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Sheet_Requested__c), &quot;&quot;,&quot;*** FULL BOTTOM COVER SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Fork_Coversheets_Requested__c), &quot;&quot;,&quot;*** BOTTOM (6&apos;) COVER SHEET ***&quot; &amp; BR()) &amp;
IF(ISBLANK(Disclosure__c), &quot;&quot;,&quot;** Disclosure: &quot; &amp; Disclosure__c + &quot; **&quot; &amp; BR())</formula>
        <name>Update Non QTY OLI description</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_OLI_Qty_ordered_field</fullName>
        <description>Copy calculated quantity to quantity ordered</description>
        <field>Qty_Ordered__c</field>
        <formula>Calculated_Quote_Quantity__c</formula>
        <name>Update OLI Qty ordered field</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_OLI_checkbox_to_Create_PO</fullName>
        <description>Set checkbox to true that a purchase order needs to be created</description>
        <field>Create_PO__c</field>
        <literalValue>1</literalValue>
        <name>Update OLI checkbox to Create PO</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_QTY_OLI_description</fullName>
        <description>Concatenate product description and special notes</description>
        <field>Order_Line_Description__c</field>
        <formula>if( ISBLANK(Clearance_Description__c) ,ProductID__r.Description &amp; BR() &amp;
if(ISPICKVAL(Flat_or_Striated__c,&quot;&quot;), &quot;&quot;,&quot;Flat Or Striated: &quot; &amp; TEXT( Flat_or_Striated__c) &amp; BR()) &amp;
if(ISPICKVAL(ProductID__r.Profile__c,&quot;&quot;), &quot;&quot;, TEXT( ProductID__r.Profile__c) &amp; BR()) &amp;
if(ISPICKVAL(ProductID__r.Sub_Profile_1__c,&quot;&quot;), &quot;&quot;, TEXT( ProductID__r.Sub_Profile_1__c) &amp; BR()) &amp;

IF(ISBLANK(Roof_Pitch__c), &quot;&quot;,&quot;(Roof Pitch: &quot; &amp; Roof_Pitch__c + &quot;)&quot; &amp; BR()) &amp;
IF(ISBLANK(Piece_Mark__c), &quot;&quot;,&quot;*** PIECE MARK: &quot; &amp; Piece_Mark__c+ &quot; ***&quot; &amp; BR()) &amp;
IF(NOT(Top_Sheet_Requested__c), &quot;&quot;,&quot;*** TOP SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Sheet_Requested__c), &quot;&quot;,&quot;*** BOTTOM SHEET ***&quot; &amp; BR()) &amp;
IF(NOT(Bottom_Fork_Coversheets_Requested__c), &quot;&quot;,&quot;*** BOTTOM (6&apos;) SHEET ***&quot; &amp; BR()) &amp;
IF(ISBLANK(Disclosure__c), &quot;&quot;,&quot;** Disclosure: &quot; &amp; Disclosure__c + &quot; **&quot; &amp; BR()),
Clearance_Description__c
)</formula>
        <name>Update QTY OLI description</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>OLI - Non-QTY Record Type Line Description</fullName>
        <actions>
            <name>Update_Non_QTY_OLI_description</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when order line item description needs to be set or updated</description>
        <formula>AND(  OR(ISCHANGED(Qty_Ordered__c), ISCHANGED( Bottom_Fork_Coversheets_Requested__c),ISCHANGED( Bottom_Sheet_Requested__c),ISCHANGED( Top_Sheet_Requested__c),ISCHANGED(Disclosure__c),     ISCHANGED( Num_Qty_of_Pieces__c ),     ISCHANGED( Length_Feet__c ),     ISCHANGED( Length_Inches__c ),     ISCHANGED( Length_Fraction_of_an_Inch__c ),    ISCHANGED( Piece_Mark__c), ISCHANGED(Flat_or_Striated__c),  ISCHANGED( Roof_Pitch__c),  ISNEW() ), RecordType.DeveloperName  &lt;&gt;  &quot;QTY&quot;, Order__r.Flag_Order_is_Being_Created__c  = FALSE )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>OLI - Non-QTY Record Type Qty Ordered</fullName>
        <actions>
            <name>Update_OLI_Qty_ordered_field</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when Qty ordered can be set or updated</description>
        <formula>AND( OR( ISCHANGED( Num_Qty_of_Pieces__c ), 
ISCHANGED( Length_Feet__c ), 
ISCHANGED( Length_Inches__c ), 
ISCHANGED( Length_Fraction_of_an_Inch__c ), 
ISCHANGED(  Flat_or_Striated__c ),
ISNEW() ), RecordType.DeveloperName  &lt;&gt;  &quot;QTY&quot;, Order__r.Flag_Order_is_Being_Created__c  = FALSE  )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>OLI - Qty Record Type Line Description</fullName>
        <actions>
            <name>Update_QTY_OLI_description</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Rule to run only when order line item description needs to be set or updated</description>
        <formula>AND(  OR(ISCHANGED(Qty_Ordered__c),     
ISCHANGED( Piece_Mark__c),    
ISCHANGED( Roof_Pitch__c),
ISCHANGED(Flat_or_Striated__c) ,
ISCHANGED(Disclosure__c),    
ISNEW() ),  
RecordType.DeveloperName = &quot;QTY&quot;,  Order__r.Flag_Order_is_Being_Created__c  = FALSE  )</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>OLI Disclosure</fullName>
        <actions>
            <name>OLI_Disclosure</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <formula>True</formula>
        <triggerType>onCreateOnly</triggerType>
    </rules>
    <rules>
        <fullName>OLI Has a Outsourced Product</fullName>
        <actions>
            <name>Update_OLI_checkbox_to_Create_PO</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Order_Line_Item__c.Outsourced_Product__c</field>
            <operation>equals</operation>
            <value>True</value>
        </criteriaItems>
        <description>Run this rule when created to set the checkbox Create PO</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
