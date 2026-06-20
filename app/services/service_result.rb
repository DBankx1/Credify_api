# Uniform success/failure wrapper returned by service objects, so
# controllers don't need to know how each service signals failure.
class ServiceResult
  attr_reader :data, :errors, :status

  def self.success(data = nil, status: :ok)
    new(success: true, data: data, status: status)
  end

  def self.failure(errors, status: :unprocessable_content)
    new(success: false, errors: Array(errors), status: status)
  end

  def initialize(success:, data: nil, errors: [], status: nil)
    @success = success
    @data = data
    @errors = errors
    @status = status
  end

  def success?
    @success
  end
end
