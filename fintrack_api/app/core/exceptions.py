from fastapi import HTTPException, status


class FinTrackException(HTTPException):
    """Base application exception — all custom errors extend this."""
    pass


class UnauthorizedException(FinTrackException):
    def __init__(self, detail: str = "Authentication required"):
        super().__init__(status_code=status.HTTP_401_UNAUTHORIZED, detail=detail)


class ForbiddenException(FinTrackException):
    def __init__(self, detail: str = "Access denied"):
        super().__init__(status_code=status.HTTP_403_FORBIDDEN, detail=detail)


class NotFoundException(FinTrackException):
    def __init__(self, resource: str = "Resource"):
        super().__init__(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"{resource} not found",
        )


class ConflictException(FinTrackException):
    def __init__(self, detail: str = "Resource already exists"):
        super().__init__(status_code=status.HTTP_409_CONFLICT, detail=detail)


class UnprocessableException(FinTrackException):
    def __init__(self, detail: str = "Unprocessable request"):
        super().__init__(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=detail
        )


class InvalidTokenException(UnauthorizedException):
    def __init__(self):
        super().__init__(detail="Invalid or expired token")


class FirebaseAuthException(UnauthorizedException):
    def __init__(self, detail: str = "Firebase token verification failed"):
        super().__init__(detail=detail)
