public without sharing class PortalProductPublic {
    
    @AuraEnabled
    public static FilteredProduct getProductDetails(id productId, String clearanceString, boolean clearanceCoil) {
        if (clearanceString != null) {
            id clearanceId = (Id)clearanceString;
            System.debug(clearanceId);
            if(clearanceId.getSobjectType() == Schema.Clearance_Coil_to_Products__c.SObjectType){
                Clearance_Coil_to_Products__c product = [SELECT id, Clearance_Product__c, Coil_PO_Line_Item__c, Inventory_Available__c, Product__c, Product__r.Name, Product__r.Profile__c, Product__r.Color__c, Product__r.Gauge__c, Product__r.Description, 
                                                         Product__r.Sub_Profile_1__c, Product__r.Sub_Profile_2__c, Product__r.Sub_Profile_3__c, Product__r.Pricing_Terms__c, Product__r.Override_Lead_Time__c,Product__r.Override_Date_Available__c,
                                                         Product__r.Paint_System__c, Product__r.defaultUnitPriceTier0__c, Product__r.defaultUnitPriceTier1__c, Product__r.defaultUnitPriceTier2__c, Product__r.defaultUnitPriceTier3__c, 
                                                         Product__r.defaultUnitPriceTier4__c, Product__r.Punched__c, Product__r.Sealer__c, Product__r.QuantityUnitOfMeasure, Product__r.Work_Order_Attachment_Required__c, Product__r.Requires_Roof_Pitch__c, 
                                                         Product__r.Material_Record_Type__c, Product__r.Products__c, Product__r.Disclosure__c, Clearance_Product__r.Discount__c, Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c,Discount_Sales_Price__c,
                                                         Clearance_Product__r.Coil_Color_Text__c, Clearance_Product__r.Coil_Gauge__c, Clearance_Product__r.Coil_Grade__c, Clearance_Product__r.Coil_Paint_System__c, Clearance_Product__r.Coil_Speciality_Finish__c,
                                                         Coil_PO_Line_Item__r.Coil_Id__c
                                                         FROM Clearance_Coil_to_Products__c 
                                                         WHERE Id = :clearanceId ];
                
                
                
                FilteredProduct toReturn = new FilteredProduct(product);
                
                if (product.Coil_PO_Line_Item__c != null) {
                    for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData 
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId = :product.Coil_PO_Line_Item__c AND (ContentDocument.Title LIKE 'Photo%') 
                                                    ORDER BY ContentDocument.Title ASC LIMIT 4]) {
                                                        toReturn.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                    }
                }
                return toReturn;
            }
            if(clearanceId.getSobjectType() == Schema.Clearance_Product__c.SObjectType){
                Clearance_Product__c product = [SELECT id,Approved_for_Portal__c, ProductID__c, Length_Feet__c, Length_Inches__c, Length_Fraction_of_an_Inch__c, Sales_Price__c, Estimated_Value_in_Coil_Inventory__c,
                                                RecordType.DeveloperName, Qty_Ordered__c, Num_Qty_of_Pieces__c, Clearance_Item_Total__c, ProductID__r.Products__c, Total_Weights_lbs__c,
                                                ProductID__r.Name, ProductID__r.Profile__c, ProductID__r.Sub_Profile_1__c, ProductID__r.Description, ProductID__r.Disclosure__c,
                                                ProductID__r.Sub_Profile_2__c, ProductID__r.Sub_Profile_3__c, ProductID__r.Pricing_Terms__c, ProductID__r.Work_Order_Attachment_Required__c,ProductID__r.Requires_Roof_Pitch__c,
                                                ProductID__r.defaultUnitPriceTier0__c, ProductID__r.defaultUnitPriceTier1__c, ProductID__r.defaultUnitPriceTier2__c, ProductID__r.Color__c,
                                                ProductID__r.Punched__c, ProductID__r.Material_Record_Type__c, ProductID__r.defaultUnitPriceTier3__c, ProductID__r.Gauge__c, ProductID__r.Paint_System__c,
                                                ProductID__r.defaultUnitPriceTier4__c, ProductID__r.Override_Lead_Time__c, ProductID__r.Override_Date_Available__c, Discount__c, Discount_Amt__c, Coil_Color_Text__c, Coil_Gauge__c, Coil_Grade__c, Coil_Paint_System__c, Coil_Speciality_Finish__c
                                                FROM Clearance_Product__c 
                                                WHERE Id = :clearanceId ];
                
                FilteredProduct toReturn = new FilteredProduct(product);
                
                for (ContentDocumentLink cdl : [SELECT ContentDocument.LatestPublishedVersion.VersionData 
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId = :clearanceId AND (ContentDocument.Title LIKE 'Photo%') 
                                                ORDER BY ContentDocument.Title ASC LIMIT 4]) {
                                                    toReturn.photos.add(EncodingUtil.base64Encode(cdl.ContentDocument.LatestPublishedVersion.VersionData));
                                                }
                return toReturn;
            }
        }
        
        return null;
    }

    @AuraEnabled
    public static Portal_Product__mdt getProductsURL(String productTitle) {
        
        if (!String.isBlank(productTitle)) {
            try {
                Portal_Product__mdt productUrl = [SELECT Title__c, Image__c, Help_URL__c, Order__c 
                                                  FROM Portal_Product__mdt 
                                                  WHERE Title__c = :productTitle
                                                  LIMIT 1];
                return productUrl;
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }else {
            return null;
        }
    }

    public class FilteredProduct {
        @AuraEnabled
        public Product2 product { get; set; }
        @AuraEnabled
        public Clearance_Product__c clearanceProduct { get; set; }
        @AuraEnabled
        public Clearance_Coil_to_Products__c clearanceCoil { get; set; }
        @AuraEnabled
        public String cc2pId { get; set; }
        @AuraEnabled
        public String cpId { get; set; }
        @AuraEnabled
        public Decimal lfAvailable { get; set; }
        @AuraEnabled
        public string coilGauge { get; set; }
        @AuraEnabled
        public string coilGrade { get; set; }
        @AuraEnabled
        public string coilPaint { get; set; }
        @AuraEnabled
        public string coilColor { get; set; }
        @AuraEnabled
        public string coilSpeciality { get; set; }
        @AuraEnabled
        public string coilId { get; set; }
        @AuraEnabled
        public string polId { get; set; }

        @AuraEnabled
        public boolean isClearance { get; set; }
        
        
        private decimal priceCache = null;
        @AuraEnabled
        public decimal price {
            get {
                if (priceCache == null) {
                    priceCache = 0;
                }
                return priceCache;
            }
        }
        
        @AuraEnabled
        public List<String> photos { get; set; }
        
        public FilteredProduct(Clearance_Coil_to_Products__c product) {
            
            this.product = product.Product__r;
            this.clearanceCoil = product;
            this.cc2pId = product.Id;
            string tierValue = null;
            
            this.priceCache = product.Discount_Sales_Price__c;
            this.lfAvailable = product.Clearance_Product__r.Estimated_Value_in_Coil_Inventory__c;

            this.coilGauge = product.Clearance_Product__r.Coil_Gauge__c;
            this.coilGrade = product.Clearance_Product__r.Coil_Grade__c;
            this.coilPaint = product.Clearance_Product__r.Coil_Paint_System__c;
            this.coilColor = product.Clearance_Product__r.Coil_Color_Text__c;

            this.coilId = product.Coil_PO_Line_Item__r.Coil_Id__c;
            this.polId = product.Coil_PO_Line_Item__c;
            
            this.clearanceProduct = product.Clearance_Product__r;
            this.coilSpeciality = product.Clearance_Product__r.Coil_Speciality_Finish__c;

            photos = new List<String>();
            this.isClearance = true;
        }
        public FilteredProduct(Clearance_Product__c product) {
            this.priceCache = product.Sales_Price__c;
            this.product = product.ProductID__r;
            this.cpId = product.Id;
            this.clearanceProduct = product;
            this.coilGauge = product.ProductID__r.Gauge__c;
            //this.coilGrade = product.ProductID__r.Coil_Grade__c;
            this.coilPaint = product.ProductID__r.Paint_System__c;
            this.coilColor = product.ProductID__r.Color__c;
            this.coilSpeciality = product.ProductID__r.Sub_Profile_1__c;
            this.lfAvailable = product.Estimated_Value_in_Coil_Inventory__c;
            
            photos = new List<String>();
            this.isClearance = true;
        }
    }
}