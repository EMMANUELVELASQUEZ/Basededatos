require 'bundler/setup'
require 'sinatra'
require 'sqlite3'
require 'json'

# --- Configuration ---
set :bind, '0.0.0.0'
set :port, 4567

DB_PATH = File.expand_path('database.db', __dir__)
ROOT_PATH = File.expand_path('..', __dir__)
ALLOWED_EXTENSIONS = ['.sql', '.txt']

# --- Helpers ---

# Helper to connect to the database
def get_db
  unless File.exist?(DB_PATH)
    halt 503, { error: "Database not found. Please run 'db_setup.rb' first." }.to_json
  end
  SQLite3::Database.new(DB_PATH)
end

# --- API Endpoints ---

# Set content type to JSON for all API routes
before '/api/*' do
  content_type :json
end

# Endpoint to get a list of all relevant files
get '/api/files' do
  begin
    files = Dir.glob(File.join(ROOT_PATH, "**", "*.{sql,txt}")).map do |path|
      File.basename(path)
    end
    { files: files }.to_json
  rescue => e
    halt 500, { error: "Failed to retrieve file list: #{e.message}" }.to_json
  end
end

# Endpoint to get the content of a specific file
get '/api/files/:filename' do
  # Sanitize filename to prevent directory traversal
  safe_filename = params['filename'].gsub(/[^a-zA-Z0-9.\-_]/, '')

  # Find the first matching file in the repository
  file_path = Dir.glob(File.join(ROOT_PATH, "**", safe_filename)).first

  if file_path && File.exist?(file_path)
    begin
      content = File.read(file_path)
      { filename: safe_filename, content: content }.to_json
    rescue => e
      halt 500, { error: "Failed to read file: #{e.message}" }.to_json
    end
  else
    halt 404, { error: "File not found: #{safe_filename}" }.to_json
  end
end

# Endpoint to get a list of all tables in the database
get '/api/tables' do
  begin
    db = get_db
    tables = db.execute("SELECT name FROM sqlite_master WHERE type='table';").flatten
    { tables: tables }.to_json
  rescue SQLite3::Exception => e
    halt 500, { error: "Database query failed: #{e.message}" }.to_json
  ensure
    db.close if db
  end
end

# Endpoint to get the content of a specific table
get '/api/tables/:table_name' do
  db = get_db
  table_name = params['table_name']

  # Sanitize table name to prevent SQL injection
  tables = db.execute("SELECT name FROM sqlite_master WHERE type='table';").flatten
  unless tables.include?(table_name)
    halt 404, { error: "Table not found: #{table_name}" }.to_json
  end

  begin
    # Use prepared statements to be safe
    stmt = db.prepare("SELECT * FROM #{table_name}")
    column_names = stmt.columns
    rows = stmt.execute.map do |row|
      Hash[column_names.zip(row)]
    end
    { table: table_name, columns: column_names, rows: rows }.to_json
  rescue SQLite3::Exception => e
    halt 500, { error: "Failed to retrieve table data: #{e.message}" }.to_json
  ensure
    db.close if db
  end
end

# --- Root Endpoint ---
get '/' do
  content_type :text
  "Backend server is running. See documentation for API endpoints."
end