class AppError extends Error {
  customErrorCode: any;
  metaData: any;
  httpCode: any;
  originalError: any;
  message: string;

  constructor(errorInfo: any, { message, originalError, metaData }: any = {}) {
    if (!errorInfo) {
      throw new Error('Invalid call to AppError');
    }

    super(message || errorInfo.message);

    this.message = message || errorInfo.message; 
    this.customErrorCode = errorInfo.customErrorCode;
    this.metaData = metaData || {};
    this.httpCode = errorInfo.httpCode || 500;

    if (originalError) {
      this.originalError = originalError;
    }
  }

  toJSON() {
    return {
        customErrorCode: this.customErrorCode,
        message: this.message,
        httpCode: this.httpCode,
        ...(Object.keys(this.metaData).length && { metaData: this.metaData })
    };
  }
}

export default AppError;
