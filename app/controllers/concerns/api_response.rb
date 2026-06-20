module ApiResponse
  extend ActiveSupport::Concern

  # Renders a model (or collection) through a JSONAPI::Serializer subclass.
  def render_resource(serializer, resource, status: :ok, **serializer_options)
    render json: serializer.new(resource, serializer_options).serializable_hash, status: status
  end

  # For responses that aren't a resource (e.g. an Auth0 token payload).
  def render_success(data, status: :ok)
    render json: { data: data }, status: status
  end

  # JSON:API-shaped error objects: { errors: [{ detail: "..." }] }
  def render_errors(errors, status: :unprocessable_content)
    render json: { errors: Array(errors).map { |message| { detail: message } } }, status: status
  end
end
