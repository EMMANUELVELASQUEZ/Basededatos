require 'bundler/setup'
require 'sqlite3'
require 'find'

# --- Database and File Configuration ---
DB_NAME = "database.db"
DB_PATH = File.expand_path(DB_NAME, __dir__)
ROOT_PATH = ".." # Root directory of the repository
ALLOWED_EXTENSIONS = ['.sql', '.txt']

# --- Utility Functions ---

# Extracts SQL statements (CREATE, INSERT) from a given text.
# It handles multi-line statements and removes potential SQL comments.
def extract_sql_statements(content)
  # Remove single-line and multi-line comments
  clean_content = content.gsub(/--.*$/, '').gsub(/\/\*.*?\*\//m, '')

  # Split statements by semicolon, remove empty lines, and strip whitespace
  statements = clean_content.split(';').map(&:strip).reject(&:empty?)

  # Filter for CREATE and INSERT statements
  statements.select { |stmt| stmt.upcase.start_with?('CREATE TABLE', 'INSERT INTO') }
end

# --- Main Script Logic ---

begin
  puts "ℹ️ Database path is set to: #{DB_PATH}"

  # Delete the old database file if it exists to ensure a fresh start
  File.delete(DB_PATH) if File.exist?(DB_PATH)

  # Initialize a new SQLite3 database
  db = SQLite3::Database.new(DB_PATH)
  puts "✅ Successfully created database: #{DB_NAME}"

  # --- Schema Creation and Data Population ---

  # Find all files with allowed extensions in the root directory
  all_files = Find.find(ROOT_PATH).select { |path| File.file?(path) && ALLOWED_EXTENSIONS.include?(File.extname(path)) }

  # Process each file to extract and execute SQL statements
  all_files.each do |file_path|
    begin
      content = File.read(file_path)
      statements = extract_sql_statements(content)

      if statements.any?
        puts "📄 Processing file: #{file_path}"
        statements.each do |stmt|
          begin
            db.execute(stmt)
            puts "   -> Executed: #{stmt.split.first}..."
          rescue SQLite3::Exception => e
            # Log errors for specific statements but continue with others
            puts "   ❌ Error executing statement in #{file_path}: #{e.message}"
            puts "      Statement: #{stmt}"
          end
        end
      end
    rescue => e
      # Log errors for file reading issues
      puts "   ⚠️ Could not read or process file #{file_path}: #{e.message}"
    end
  end

  puts "\n🎉 Database setup is complete!"

rescue SQLite3::Exception => e
  # Handle errors related to database creation
  puts "❌ An error occurred during database setup: #{e.message}"
ensure
  # Always close the database connection
  db.close if db

  # Final check to confirm if the database file exists
  if File.exist?(DB_PATH)
    puts "✅ Verification successful: #{DB_NAME} exists at #{DB_PATH}."
  else
    puts "❌ Verification failed: #{DB_NAME} does not exist at #{DB_PATH}."
  end
end