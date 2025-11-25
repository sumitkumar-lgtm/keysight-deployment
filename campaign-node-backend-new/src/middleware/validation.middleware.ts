import { ErrorResponse } from "../utils/response.utils"
import AppError from "../utils/appError.utils"
import errorConstants from "../constants/error.constants"

/**
 * A middleware to validate params, query and body in the route using JOI validation schema
 * @param {OBJECT} validators Object with
 * keys as p (params), q (query) and b (body) and
 * value as JOI schema object
 * example:- { p :idValidator, b: createEntityValidator }
 */
const validate = (validators: object) => async (request: any, response: any, next: any) => {
  try {
    const joiOptions = {
      abortEarly: false,
      errors: {
        label: 'key',
        wrap: { label: false },
      },
    }

    const errors = Object.entries(validators).map(([type, schema]) => {
      let errorObj

      switch (type) {
        case "p":
          errorObj = (schema.validate(request.params, joiOptions) as any).error
          break
        case "q":
          errorObj = (schema.validate(request.query, joiOptions) as any).error
          break
        case "b":
          errorObj = (schema.validate(request.body, joiOptions) as any).error
          break
        case "h":
          errorObj = (schema.validate(request.headers, joiOptions) as any).error
          break
        case "f":
          errorObj = (schema.validate(request?.file ? request.file : {}, joiOptions) as any).error
          break
      }

      if (errorObj) {
        return errorObj.details.map((d: any) => d.message)
      }

      return undefined
    }).flat()

    const hasErrors = errors.some((err) => err !== undefined)

    if (hasErrors) {
      const errorList = errors.filter(Boolean)
      throw new AppError(errorConstants.BAD_REQUEST, { message: errorList[0] })
    }

    next()
  } catch (error) {
    ErrorResponse(request, response, error)
  }
}


export default validate
