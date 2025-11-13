import { LightningElement, api} from 'lwc';

export default class OperatorLane extends LightningElement {
    @api isOperator;
    _operator;
    @api set operator(value) {
        this._operator = value;
        
    }
    get operator() {
        return this._operator;
    }

    
}