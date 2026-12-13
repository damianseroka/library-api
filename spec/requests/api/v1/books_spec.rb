require "rails_helper"

# Responses are checked against docs/openapi.yaml with assert_response_schema_confirm.
# Exact fields are covered by the serializer specs, validation rules by the model specs.
RSpec.describe "Books API", type: :request do
  describe "GET /api/v1/books" do
    it "returns the books ordered by id" do
      create(:book, serial_number: "000002")
      create(:book, serial_number: "000001")

      get "/api/v1/books"

      assert_response_schema_confirm(200)
      expect(json_data.pluck("serial_number")).to eq([ "000002", "000001" ])
    end

    it "returns the status and dates of the active borrowing" do
      book = create(:book)
      create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 10, 12, 0), due_on: Date.new(2027, 2, 9))

      get "/api/v1/books"

      expect(json_data.sole).to include(
        "status" => "borrowed",
        "borrowed_at" => "2027-01-10T12:00:00.000+01:00",
        "due_on" => "2027-02-09"
      )
    end

    it "does not run a query per book" do
      create_list(:borrowing, 3)

      expect { get "/api/v1/books" }.not_to exceed_query_limit(3)
    end

    context "with pagination" do
      before do
        create(:book, serial_number: "000001")
        create(:book, serial_number: "000002")
        create(:book, serial_number: "000003")
      end

      it "returns 25 books per page by default" do
        get "/api/v1/books"

        assert_response_schema_confirm(200)
        expect(response.parsed_body["meta"]).to eq(
          "page" => 1, "per_page" => 25, "total_pages" => 1, "total_count" => 3
        )
      end

      it "returns the requested page" do
        get "/api/v1/books", params: { page: 2, per_page: 2 }

        assert_response_schema_confirm(200)
        expect(json_data.pluck("serial_number")).to eq([ "000003" ])
        expect(response.parsed_body["meta"]).to eq(
          "page" => 2, "per_page" => 2, "total_pages" => 2, "total_count" => 3
        )
      end

      it "caps per_page at 100" do
        get "/api/v1/books", params: { per_page: 500 }

        expect(response.parsed_body["meta"]).to include("per_page" => 100)
      end

      it "returns an empty list for a page past the end" do
        get "/api/v1/books", params: { page: 3, per_page: 2 }

        assert_response_schema_confirm(200)
        expect(json_data).to eq([])
      end
    end
  end

  describe "GET /api/v1/books/:id" do
    let(:book) { create(:book, serial_number: "000123") }

    it "returns the book with its borrowings, newest first" do
      older = create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 1, 12, 0), returned_at: Time.current)
      newer = create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 10, 12, 0))

      get "/api/v1/books/#{book.id}"

      assert_response_schema_confirm(200)
      expect(json_data).to include("serial_number" => "000123", "status" => "borrowed")
      expect(json_data["borrowings"].pluck("id")).to eq([ newer.id, older.id ])
    end

    it "does not run a query per borrowing" do
      create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 1, 12, 0), returned_at: Time.current)
      create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 5, 12, 0), returned_at: Time.current)
      create(:borrowing, book:, borrowed_at: Time.zone.local(2027, 1, 10, 12, 0))

      expect { get "/api/v1/books/#{book.id}" }.not_to exceed_query_limit(3)
    end

    context "when the book does not exist" do
      it "returns 404" do
        get "/api/v1/books/0"

        assert_response_schema_confirm(404)
        expect(json_error).to eq("code" => "not_found", "message" => "Book not found")
      end
    end
  end

  describe "POST /api/v1/books" do
    it "creates the book" do
      expect {
        json_request :post, "/api/v1/books", serial_number: "000123", title: "Lalka", author: "Bolesław Prus"
      }.to change(Book, :count).by(1)
    end

    it "returns the created book" do
      json_request :post, "/api/v1/books", serial_number: "000123", title: "Lalka", author: "Bolesław Prus"

      assert_response_schema_confirm(201)
      expect(json_data).to include(
        "serial_number" => "000123",
        "title" => "Lalka",
        "author" => "Bolesław Prus",
        "status" => "available",
        "borrowings" => []
      )
    end

    context "with invalid params" do
      it "does not create the book" do
        expect {
          json_request :post, "/api/v1/books", serial_number: "12", title: "Lalka", author: "Bolesław Prus"
        }.not_to change(Book, :count)
      end

      it "returns 422 with the validation errors" do
        json_request :post, "/api/v1/books", serial_number: "12", title: "Lalka", author: "Bolesław Prus"

        assert_response_schema_confirm(422)
        expect(json_error).to eq(
          "code" => "validation_failed",
          "message" => "Validation failed",
          "details" => { "serial_number" => [ "must be exactly 6 digits" ] }
        )
      end
    end
  end

  describe "DELETE /api/v1/books/:id" do
    let!(:book) { create(:book) }

    it "deletes the book" do
      expect { delete "/api/v1/books/#{book.id}" }.to change(Book, :count).by(-1)
    end

    it "returns 204 with an empty body" do
      delete "/api/v1/books/#{book.id}"

      assert_response_schema_confirm(204)
      expect(response.body).to be_empty
    end

    context "when the book does not exist" do
      it "returns 404" do
        delete "/api/v1/books/0"

        assert_response_schema_confirm(404)
        expect(json_error).to eq("code" => "not_found", "message" => "Book not found")
      end
    end
  end

  describe "POST /api/v1/books/:id/borrow" do
    let(:book) { create(:book) }
    let!(:reader) { create(:reader, card_number: "000456") }

    it "lends the book to the reader with the card number" do
      json_request :post, "/api/v1/books/#{book.id}/borrow", card_number: "000456"

      expect(book.active_borrowing.reader).to eq(reader)
    end

    it "returns 201 with the borrowed book" do
      json_request :post, "/api/v1/books/#{book.id}/borrow", card_number: "000456"

      assert_response_schema_confirm(201)
      expect(json_data["status"]).to eq("borrowed")
      expect(json_data["borrowings"].sole["reader"]).to include("card_number" => "000456")
    end

    context "when the book is already borrowed" do
      before { create(:borrowing, book:) }

      it "returns 409" do
        json_request :post, "/api/v1/books/#{book.id}/borrow", card_number: "000456"

        assert_response_schema_confirm(409)
        expect(json_error).to eq("code" => "book_already_borrowed", "message" => "Book is already borrowed")
      end
    end

    context "without a card number" do
      it "returns 400" do
        json_request :post, "/api/v1/books/#{book.id}/borrow", {}

        assert_response_schema_confirm(400)
        expect(json_error).to eq("code" => "parameter_missing", "message" => "Missing parameter: card_number")
      end
    end

    context "with an unknown card number" do
      it "returns 422" do
        json_request :post, "/api/v1/books/#{book.id}/borrow", card_number: "999999"

        assert_response_schema_confirm(422)
        expect(json_error).to eq(
          "code" => "validation_failed",
          "message" => "Validation failed",
          "details" => { "card_number" => [ "not found" ] }
        )
      end
    end

    context "when the book does not exist" do
      it "returns 404" do
        json_request :post, "/api/v1/books/0/borrow", card_number: "000456"

        assert_response_schema_confirm(404)
        expect(json_error).to eq("code" => "not_found", "message" => "Book not found")
      end
    end
  end

  describe "POST /api/v1/books/:id/return" do
    let(:book) { create(:book) }

    context "with an active borrowing" do
      let!(:borrowing) { create(:borrowing, book:) }

      it "ends the borrowing" do
        post "/api/v1/books/#{book.id}/return"

        expect(borrowing.reload.returned_at).to be_present
      end

      it "returns 200 with the available book" do
        post "/api/v1/books/#{book.id}/return"

        assert_response_schema_confirm(200)
        expect(json_data["status"]).to eq("available")
      end
    end

    context "when the book is not borrowed" do
      it "returns 409" do
        post "/api/v1/books/#{book.id}/return"

        assert_response_schema_confirm(409)
        expect(json_error).to eq("code" => "book_not_borrowed", "message" => "Book is not borrowed")
      end
    end

    context "when the book does not exist" do
      it "returns 404" do
        post "/api/v1/books/0/return"

        assert_response_schema_confirm(404)
        expect(json_error).to eq("code" => "not_found", "message" => "Book not found")
      end
    end
  end
end
