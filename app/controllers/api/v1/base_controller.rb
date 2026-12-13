module Api
  module V1
    class BaseController < ApplicationController
      include Pagy::Method

      DEFAULT_PER_PAGE = 25
      MAX_PER_PAGE = 100

      DOMAIN_ERROR_CODES = {
        Book::AlreadyBorrowed => "book_already_borrowed",
        Book::NotBorrowed => "book_not_borrowed"
      }.freeze

      rescue_from ActiveRecord::RecordNotFound do |error|
        render_error :not_found, "not_found", "#{error.model || 'Resource'} not found"
      end

      rescue_from ActionController::ParameterMissing do |error|
        render_error :bad_request, "parameter_missing", "Missing parameter: #{error.param}"
      end

      rescue_from ActiveRecord::RecordInvalid do |error|
        render_validation_failed error.record.errors.to_hash
      end

      rescue_from DomainError do |error|
        render_error :conflict, DOMAIN_ERROR_CODES.fetch(error.class), error.message
      end

      private

      def render_data(resource, serializer, status: :ok)
        render json: { data: serializer.new(resource).serializable_hash }, status:
      end

      def render_page(relation, serializer)
        pagy, records =
          pagy(:offset, relation.order(:id), limit: DEFAULT_PER_PAGE, client_limit: MAX_PER_PAGE, limit_key: "per_page")

        render json: {
          data: serializer.new(records).serializable_hash,
          meta: { page: pagy.page, per_page: pagy.limit, total_pages: pagy.pages, total_count: pagy.count }
        }
      end

      def render_validation_failed(details)
        render_error :unprocessable_content, "validation_failed", "Validation failed", details:
      end

      def render_error(status, code, message, details: nil)
        error = { code:, message: }
        error[:details] = details if details
        render json: { error: }, status:
      end
    end
  end
end
