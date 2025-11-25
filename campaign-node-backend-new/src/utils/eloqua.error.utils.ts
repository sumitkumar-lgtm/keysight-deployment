export const eloquaResposeMessage = (err: any) => {
	let message = 'Something went wrong while contacting Eloqua.';

	if (err.response) {
		switch (err.response.status) {
			case 400:
				message = 'Invalid request sent to Eloqua.';
				break;
			case 403:
				message = 'Forbidden. Your Eloqua account does not have access.';
				break;
			case 404:
				message = 'Requested Eloqua resource was not found.';
				break;
			case 500:
				message = 'Eloqua service error. Please try again later.';
				break;
			default:
				message = `Eloqua returned error ${err.response.status}.`;
		}
	} else if (err.request) {
		message = 'No response received from Eloqua. Network issue or timeout.';
	} else {
		message = `Unexpected error: ${err.message}`;
	}

	return message;
}