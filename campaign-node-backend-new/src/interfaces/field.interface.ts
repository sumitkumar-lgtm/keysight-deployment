export interface ICampaignField extends Document {
  campaignFieldId: number;
  campaignFieldName: string;
  campaignFieldValue: string[];
  isAdminSelected: boolean;
  metadata: object;
  optionList: object;
  teamDetails: string[];
};

export interface ICampaignMetaField extends Document {
  field: string;
  campaignValues: Record<string, any> | any;
  displayCampaignValues: Record<string, any> | any;
  fieldType: string;
  useBy: string;
  isInclude?: boolean; // Optional with default value false
  isRequired?: boolean;
  fieldColumn?: string;
  isAdminUsed?: boolean;
  isFieldNameUpdatable?: boolean;
  dependency?: string;
  description?: string;
  valuesDependOn?: string
};

export interface IFieldUpdate {
  field: string;
  isInclude: boolean;
  isRequired: boolean;
}
