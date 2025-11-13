public class UpdateProductPrices {
	
    public Id MPFId { get; set; }
    public Metroll_Pricing_Formulas__c MetrollPricingFormulas { get; set; }

    
    public UpdateProductPrices(ApexPages.StandardController controller) {
    	MetrollPricingFormulas =  (Metroll_Pricing_Formulas__c) controller.getRecord();
    	MPFId = MetrollPricingFormulas.Id;
    }

    //Method that can is called from the Visual Force page action attribute
    public PageReference getProducts() {
       
        updateProducts(MPFId);

       PageReference pageRef = new PageReference('/'+MPFId);
        pageRef.setRedirect(true);
       return pageRef; 
    }
    @future
    public static void updateProducts(Id MPFIds) {
        List<Metroll_Pricing_Formulas__c> mpfs = [SELECT id,Coil_Cost_Per_LF__c,T0_Markup_Percentage__c,T1_Markup_Percentage__c,T2_Markup_Percentage__c,T3_Markup_Percentage__c,T4_Markup_Percentage__c,
                                         Product_Base_Cost__c,Official_Date_Updated__c,Formula_Type__c,RecordTypeId,valCoilWidth__c,trim_cst_length_adder_greater__c,trim_cst_length_adder_lessthan__c,
                                          (SELECT id,defaultUnitPriceTier0__c,defaultUnitPriceTier1__c,defaultUnitPriceTier2__c,defaultUnitPriceTier3__c,defaultUnitPriceTier4__c,
                                           Mother_Weight_LB_Purlin__c, Metroll_Pricing_Formula__c,Date_Cost_Updated_in_System__c, Trim_Girth__c, Trim_Pricing_Formula_Custom_Length__c,LF_Per_Fixed_Length_Piece__c
                                           FROM Products__r WHERE IsActive = true)
                                         FROM Metroll_Pricing_Formulas__c WHERE id =: MPFIds];
        List<Product2> productToUpdate = new List<Product2>();
        for(Metroll_Pricing_Formulas__c mpf: mpfs){
            for(Product2 prod : mpf.Products__r){
                //f01
                if(mpf.Formula_Type__c == 'F01 - $/(1-T%)'){
                    prod.Date_Cost_Updated_in_System__c = System.Now();
                    prod.Current_Cost_Price__c = mpf.Product_Base_Cost__c.setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier0__c = (mpf.Product_Base_Cost__c / (1-mpf.T0_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier1__c = (mpf.Product_Base_Cost__c / (1-mpf.T1_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier2__c = (mpf.Product_Base_Cost__c / (1-mpf.T2_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier3__c = (mpf.Product_Base_Cost__c / (1-mpf.T3_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier4__c = (mpf.Product_Base_Cost__c / (1-mpf.T4_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    productToUpdate.add(prod);
                }
                //f02 purlin
                else if(mpf.Formula_Type__c == 'F02 - z * $/(1-T%)'){
                    prod.Date_Cost_Updated_in_System__c = System.Now();
                    prod.Current_Cost_Price__c = (prod.Mother_Weight_LB_Purlin__c*mpf.Coil_Cost_Per_LF__c).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier0__c = ((prod.Mother_Weight_LB_Purlin__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T0_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier1__c = ((prod.Mother_Weight_LB_Purlin__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T1_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier2__c = ((prod.Mother_Weight_LB_Purlin__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T2_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier3__c = ((prod.Mother_Weight_LB_Purlin__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T3_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier4__c = ((prod.Mother_Weight_LB_Purlin__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T4_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    productToUpdate.add(prod);
                }
                //f03 trim
                else if(mpf.Formula_Type__c == 'F03 - Metroll Trims'){
                    //Custom length
                    if(prod.Trim_Pricing_Formula_Custom_Length__c == true){
                        //Trim girth less than 20 (B13)
                        if(prod.Trim_Girth__c < 20){
                            prod.Date_Cost_Updated_in_System__c = System.Now();
                    		prod.Current_Cost_Price__c = mpf.Coil_Cost_Per_LF__c.setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier0__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T0_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_greater__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier1__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T1_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_greater__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier2__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T2_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_greater__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier3__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T3_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_greater__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier4__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T4_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_greater__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		productToUpdate.add(prod);
                        }
                        //Trim girth greater than 20 (B14)
                        else if(prod.Trim_Girth__c >= 20){
                            prod.Date_Cost_Updated_in_System__c = System.Now();
                    		prod.Current_Cost_Price__c = (mpf.Coil_Cost_Per_LF__c).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier0__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T0_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_lessthan__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier1__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T1_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_lessthan__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier2__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T2_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_lessthan__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier3__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T3_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_lessthan__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		prod.defaultUnitPriceTier4__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T4_Markup_Percentage__c/100) / (1-mpf.trim_cst_length_adder_lessthan__c/100)).setScale(2, RoundingMode.HALF_UP);
                    		productToUpdate.add(prod);
                        }
                    }
                    //Standard length
                    else if(prod.Trim_Pricing_Formula_Custom_Length__c == false){
                        prod.Date_Cost_Updated_in_System__c = System.Now();
                    	prod.Current_Cost_Price__c = (mpf.Coil_Cost_Per_LF__c).setScale(2, RoundingMode.HALF_UP);
                    	prod.defaultUnitPriceTier0__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T0_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    	prod.defaultUnitPriceTier1__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T1_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    	prod.defaultUnitPriceTier2__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T2_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    	prod.defaultUnitPriceTier3__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T3_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    	prod.defaultUnitPriceTier4__c = ((prod.Trim_Girth__c / mpf.valCoilWidth__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T4_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    	productToUpdate.add(prod);
                    }
                }
                //f04 bdeck
                else if(mpf.Formula_Type__c == 'F04 - (y * $)/(1-T%)'){
                    prod.Date_Cost_Updated_in_System__c = System.Now();
                    prod.Current_Cost_Price__c = (prod.LF_Per_Fixed_Length_Piece__c*mpf.Coil_Cost_Per_LF__c).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier0__c = ((prod.LF_Per_Fixed_Length_Piece__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T0_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier1__c = ((prod.LF_Per_Fixed_Length_Piece__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T1_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier2__c = ((prod.LF_Per_Fixed_Length_Piece__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T2_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier3__c = ((prod.LF_Per_Fixed_Length_Piece__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T3_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    prod.defaultUnitPriceTier4__c = ((prod.LF_Per_Fixed_Length_Piece__c * mpf.Coil_Cost_Per_LF__c)/(1-mpf.T4_Markup_Percentage__c/100)).setScale(2, RoundingMode.HALF_UP);
                    productToUpdate.add(prod);
                }
            }
        }
        update productToUpdate;
        
        
    }

    
}