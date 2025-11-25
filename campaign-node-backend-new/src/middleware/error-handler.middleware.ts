import { NextFunction, Request, Response } from "express"
import { ErrorResponse } from "../utils/response.utils"

export default (error: any, request: Request, response: Response, _next: NextFunction): void => {
  ErrorResponse(request, response, error)
}
