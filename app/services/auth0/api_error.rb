module Auth0
  # Raised whenever a call to an Auth0 API responds with a non-2xx status.
  class ApiError < StandardError
    attr_reader :status, :body

    def initialize(message, status: nil, body: nil)
      @status = status
      @body = body
      super(message)
    end
  end
end
