--[[
Copyright (c) 2010 MTA: Paradise
Copyright (c) 2020 DownTown RolePlay

This program is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see <http://www.gnu.org/licenses/>.
]]

local DB_CONFIG = {
	type = "mysql", -- "mysql" o "sqlite"

	-- Configuración SQLite (usada si type == "sqlite")
	sqlitePath = "server.db", -- Se guarda en resources/sql/server.db

	-- Configuración MySQL / MariaDB (usada si type == "mysql")
	host = "127.0.0.1",
	port = 3306,
	dbname = "NOMBRE_DB",
	user = "USUARIO_DB",
	password = "CLAVE_DB",
	socket = "", -- Opcional en Linux, ej: "/var/lib/mysql/mysql.sock" (dejar vacío para TCP)
	charset = "utf8mb4",

	-- Opciones adicionales de dbConnect
	options = "autoreconnect=1;batch=1;share=1;log=1",

	-- Creación automática de tablas si la base de datos está vacía
	autoInit = true,
	schemaFile = "server.sql",
	checkTable = "wcf1_user",
}

local connection = nil

local function trim( str )
	return ( str:gsub( "^%s+", "" ):gsub( "%s+$", "" ) )
end

local function stripCommentsAndSplit( sql )
	local statements = { }
	local current = { }
	local len = #sql
	local i = 1
	local inSingleQuote = false

	while i <= len do
		local c = sql:sub( i, i )
		local nextChar = sql:sub( i + 1, i + 1 )

		if inSingleQuote then
			current[ #current + 1 ] = c
			if c == "\\" and nextChar ~= "" then
				current[ #current + 1 ] = nextChar
				i = i + 2
			elseif c == "'" then
				if nextChar == "'" then
					current[ #current + 1 ] = nextChar
					i = i + 2
				else
					inSingleQuote = false
					i = i + 1
				end
			else
				i = i + 1
			end
		else
			if c == "-" and nextChar == "-" then
				i = i + 2
				while i <= len and sql:sub( i, i ) ~= "\n" do
					i = i + 1
				end
			elseif c == "/" and nextChar == "*" then
				i = i + 2
				while i <= len do
					if sql:sub( i, i ) == "*" and sql:sub( i + 1, i + 1 ) == "/" then
						i = i + 2
						break
					end
					i = i + 1
				end
			elseif c == "'" then
				inSingleQuote = true
				current[ #current + 1 ] = c
				i = i + 1
			elseif c == ";" then
				local stmt = trim( table.concat( current ) )
				if stmt ~= "" then
					statements[ #statements + 1 ] = stmt
				end
				current = { }
				i = i + 1
			else
				current[ #current + 1 ] = c
				i = i + 1
			end
		end
	end

	local tail = trim( table.concat( current ) )
	if tail ~= "" then
		statements[ #statements + 1 ] = tail
	end

	return statements
end

local function splitTopLevelCommas( body )
	local parts = { }
	local current = { }
	local depth = 0
	local inSingleQuote = false
	local len = #body
	local i = 1

	while i <= len do
		local c = body:sub( i, i )
		local nextChar = body:sub( i + 1, i + 1 )

		if inSingleQuote then
			current[ #current + 1 ] = c
			if c == "'" then
				if nextChar == "'" then
					current[ #current + 1 ] = nextChar
					i = i + 2
				else
					inSingleQuote = false
					i = i + 1
				end
			else
				i = i + 1
			end
		else
			if c == "'" then
				inSingleQuote = true
				current[ #current + 1 ] = c
			elseif c == "(" then
				depth = depth + 1
				current[ #current + 1 ] = c
			elseif c == ")" then
				depth = math.max( 0, depth - 1 )
				current[ #current + 1 ] = c
			elseif c == "," and depth == 0 then
				local part = trim( table.concat( current ) )
				if part ~= "" then
					parts[ #parts + 1 ] = part
				end
				current = { }
			else
				current[ #current + 1 ] = c
			end
			i = i + 1
		end
	end

	local tail = trim( table.concat( current ) )
	if tail ~= "" then
		parts[ #parts + 1 ] = tail
	end

	return parts
end

local function adaptStatementForSQLite( stmt )
	-- Ignorar directivas exclusivas de MySQL si aparecieran
	local upper = stmt:upper( )
	if upper:match( "^SET%s+" ) or upper:match( "^START%s+TRANSACTION" ) or upper:match( "^COMMIT$" ) then
		return nil
	end

	-- Convertir INSERT IGNORE -> INSERT OR IGNORE
	if upper:match( "^INSERT%s+IGNORE%s+INTO" ) then
		stmt = stmt:gsub( "^[Ii][Nn][Ss][Ee][Rr][Tt]%s+[Ii][Gg][Nn][Oo][Rr][Ee]%s+[Ii][Nn][Tt][Oo]", "INSERT OR IGNORE INTO", 1 )
		return stmt
	end

	-- Adaptar CREATE TABLE
	local upperStmt = stmt:upper( )
	if not upperStmt:match( "^CREATE%s+TABLE%s+" ) then
		return stmt
	end
	local openPos = stmt:find( "%(" )
	local closePos = stmt:match( ".*()%)" )
	if not openPos or not closePos or closePos <= openPos then
		return stmt
	end
	local header = stmt:sub( 1, openPos )
	local body = stmt:sub( openPos + 1, closePos - 1 )

	local defs = splitTopLevelCommas( body )
	local autoIncCol = nil
	local processed = { }

	for _, def in ipairs( defs ) do
		local defUpper = def:upper( )
		if defUpper:find( "AUTO_INCREMENT", 1, true ) then
			local colName = def:match( "^`([^`]+)`" ) or def:match( "^([%w_]+)" )
			if colName then
				autoIncCol = colName
				processed[ #processed + 1 ] = "`" .. colName .. "` INTEGER PRIMARY KEY AUTOINCREMENT"
			end
		else
			local clean = def
			clean = clean:gsub( "[Uu][Nn][Ss][Ii][Gg][Nn][Ee][Dd]", "" )
			clean = clean:gsub( "[Cc][Hh][Aa][Rr][Aa][Cc][Tt][Ee][Rr]%s+[Ss][Ee][Tt]%s+[%w_]+", "" )
			clean = clean:gsub( "[Cc][Oo][Ll][Ll][Aa][Tt][Ee]%s+[%w_]+", "" )
			clean = clean:gsub( "[Cc][Uu][Rr][Rr][Ee][Nn][Tt]_[Tt][Ii][Mm][Ee][Ss][Tt][Aa][Mm][Pp]%s*%(%s*%)", "CURRENT_TIMESTAMP" )
			clean = clean:gsub( "[Mm][Ee][Dd][Ii][Uu][Mm][Tt][Ee][Xx][Tt]", "TEXT" )
			clean = clean:gsub( "%s+", " " )
			clean = trim( clean )
			processed[ #processed + 1 ] = clean
		end
	end

	-- Si hay columna AUTOINCREMENT, quitar PRIMARY KEY (`col`) duplicado
	if autoIncCol then
		local filtered = { }
		for _, def in ipairs( processed ) do
			local pkCol = def:match( "^[Pp][Rr][Ii][Mm][Aa][Rr][Yy]%s+[Kk][Ee][Yy]%s*%(%s*`?([^`)%s]+)`?%s*%)$" )
			if not ( pkCol and pkCol:lower( ) == autoIncCol:lower( ) ) then
				filtered[ #filtered + 1 ] = def
			end
		end
		processed = filtered
	end

	return header .. "\n  " .. table.concat( processed, ",\n  " ) .. "\n)"
end

local function tableExists( tableName )
	if not connection or not isElement( connection ) then
		return false
	end

	local qh
	if DB_CONFIG.type == "sqlite" then
		qh = dbQuery( connection, "SELECT name FROM sqlite_master WHERE type='table' AND name=?", tableName )
	else
		qh = dbQuery( connection, "SHOW TABLES LIKE ?", tableName )
	end

	if not qh then
		return false
	end

	local result = dbPoll( qh, -1 )
	return type( result ) == "table" and #result > 0
end

local function initSchema( )
	if not DB_CONFIG.autoInit or not DB_CONFIG.schemaFile then
		return true
	end

	if tableExists( DB_CONFIG.checkTable ) then
		return true
	end

	if not fileExists( DB_CONFIG.schemaFile ) then
		outputDebugString( "[sql] No se encontró el archivo de esquema '" .. DB_CONFIG.schemaFile .. "' para inicializar la base de datos.", 2 )
		return false
	end

	local file = fileOpen( DB_CONFIG.schemaFile, true )
	if not file then
		outputDebugString( "[sql] No se pudo abrir '" .. DB_CONFIG.schemaFile .. "'.", 1 )
		return false
	end

	local size = fileGetSize( file )
	local content = fileRead( file, size )
	fileClose( file )

	if not content or content == "" then
		outputDebugString( "[sql] El archivo de esquema '" .. DB_CONFIG.schemaFile .. "' está vacío.", 1 )
		return false
	end

	local statements = stripCommentsAndSplit( content )
	local executed = 0
	local errors = 0

	outputDebugString( "[sql] Inicializando esquema (" .. DB_CONFIG.type .. ") desde '" .. DB_CONFIG.schemaFile .. "'...", 3 )

	for _, rawStmt in ipairs( statements ) do
		local stmt = rawStmt
		if DB_CONFIG.type == "sqlite" then
			stmt = adaptStatementForSQLite( stmt )
		end

		if stmt and stmt ~= "" then
			local qh = dbQuery( connection, stmt )
			if not qh then
				errors = errors + 1
				outputDebugString( "[sql] Error al preparar sentencia de esquema: " .. stmt:sub( 1, 120 ), 1 )
			else
				local res, errCode, errMsg = dbPoll( qh, -1 )
				if res == false then
					errors = errors + 1
					outputDebugString( "[sql] Error de esquema (" .. tostring( errCode ) .. "): " .. tostring( errMsg ) .. " | " .. stmt:sub( 1, 120 ), 1 )
				else
					executed = executed + 1
				end
			end
		end
	end

	outputDebugString( "[sql] Esquema inicializado: " .. executed .. " sentencias ejecutadas, " .. errors .. " errores.", errors == 0 and 3 or 1 )
	return errors == 0
end

-- connection functions
local function connect( )
	local dbType = tostring( DB_CONFIG.type or "mysql" ):lower( )
	DB_CONFIG.type = dbType

	if dbType == "sqlite" then
		connection = dbConnect( "sqlite", DB_CONFIG.sqlitePath, "", "", "share=1;log=1" )
		if connection then
			local qh = dbQuery( connection, "PRAGMA journal_mode=WAL;" )
			if qh then
				dbPoll( qh, -1 )
			end
			outputDebugString( "[sql] Conectado correctamente a SQLite (" .. tostring( DB_CONFIG.sqlitePath ) .. ").", 3 )
			return true
		else
			outputDebugString( "[sql] Error al conectar con SQLite (" .. tostring( DB_CONFIG.sqlitePath ) .. ").", 1 )
			return false
		end
	elseif dbType == "mysql" then
		local dsn = "dbname=" .. tostring( DB_CONFIG.dbname ) .. ";host=" .. tostring( DB_CONFIG.host ) .. ";port=" .. tostring( DB_CONFIG.port )
		if DB_CONFIG.charset and DB_CONFIG.charset ~= "" then
			dsn = dsn .. ";charset=" .. tostring( DB_CONFIG.charset )
		end
		if DB_CONFIG.socket and DB_CONFIG.socket ~= "" then
			dsn = dsn .. ";unix_socket=" .. tostring( DB_CONFIG.socket )
		end

		connection = dbConnect( "mysql", dsn, DB_CONFIG.user, DB_CONFIG.password, DB_CONFIG.options )
		if connection then
			if DB_CONFIG.user == "root" then
				setTimer( outputDebugString, 100, 1, "ATENCIÓN: Se ha conectado usando el usuario root, y no es recomendable.", 2 )
			end
			outputDebugString( "[sql] Conectado correctamente a MySQL (" .. tostring( DB_CONFIG.dbname ) .. ").", 3 )
			return true
		else
			outputDebugString( "[sql] Error al conectar con MySQL.", 1 )
			return false
		end
	else
		outputDebugString( "[sql] Tipo de base de datos no soportado: '" .. tostring( dbType ) .. "'. Use 'mysql' o 'sqlite'.", 1 )
		return false
	end
end

local function disconnect( )
	if connection and isElement( connection ) then
		destroyElement( connection )
		connection = nil
	end
end

local function checkConnection( )
	if not connection or not isElement( connection ) then
		return connect( )
	end
	return true
end

addEventHandler( "onResourceStart", resourceRoot,
	function( )
		if not connect( ) then
			if hasObjectPermissionTo( resource, "function.shutdown" ) then
				shutdown( "Database failed to connect." )
			end
			cancelEvent( true, "Database failed to connect." )
		else
			initSchema( )
		end
	end
)

addEventHandler( "onResourceStop", resourceRoot,
	function( )
		disconnect( )
	end
)

--

function getDatabaseType( )
	return DB_CONFIG.type
end

function escape_string( str )
	if type( str ) == "string" then
		if not checkConnection( ) then
			return ( str:gsub( "'", "''" ) )
		end
		local prepared = dbPrepareString( connection, "?", str )
		if prepared and #prepared >= 2 and prepared:sub( 1, 1 ) == "'" and prepared:sub( -1 ) == "'" then
			return prepared:sub( 2, -2 )
		end
		return ( str:gsub( "'", "''" ) )
	elseif type( str ) == "number" then
		return tostring( str )
	end
end

local function formatQuery( str, ... )
	local argc = select( "#", ... )
	if argc > 0 then
		local t = { ... }
		for k = 1, argc do
			t[ k ] = escape_string( tostring( t[ k ] ) ) or ""
		end
		str = str:format( unpack( t, 1, argc ) )
	end
	return str
end

local function executePoll( str, ... )
	if not checkConnection( ) then
		return false, nil, nil, "No database connection"
	end

	local queryStr = formatQuery( str, ... )
	local qh = dbQuery( connection, queryStr )
	if not qh then
		return false, nil, nil, "dbQuery failed"
	end

	local result, numAffectedRows, lastInsertId = dbPoll( qh, -1 )
	if result == false then
		return false, nil, nil, tostring( lastInsertId or numAffectedRows or "Unknown SQL error" )
	end

	return result, numAffectedRows, lastInsertId, nil
end

function query_free( str, ... )
	if sourceResource == getResourceFromName( "runcode" ) then
		return false
	end

	local result, _, _, err = executePoll( str, ... )
	if result == false then
		return false, err
	end
	return true
end

function query_assoc( str, ... )
	if sourceResource == getResourceFromName( "runcode" ) then
		return false
	end

	local result, _, _, err = executePoll( str, ... )
	if result == false then
		return false, err
	end

	local t = { }
	for _, row in ipairs( result ) do
		local num = #t + 1
		t[ num ] = { }
		for key, value in pairs( row ) do
			if value ~= nil then
				t[ num ][ key ] = tonumber( value ) or value
			end
		end
	end
	return t
end

function query_assoc_single( str, ... )
	if sourceResource == getResourceFromName( "runcode" ) then
		return false
	end

	local result, _, _, err = executePoll( str, ... )
	if result == false then
		return false, err
	end

	local row = result[ 1 ]
	if row then
		local t = { }
		for key, value in pairs( row ) do
			if value ~= nil then
				t[ key ] = tonumber( value ) or value
			end
		end
		return t
	end
	return false
end

function query_insertid( str, ... )
	if sourceResource == getResourceFromName( "runcode" ) then
		return false
	end

	local result, _, lastInsertId, err = executePoll( str, ... )
	if result == false then
		return false, err
	end
	return lastInsertId
end

function query_affected_rows( str, ... )
	if sourceResource == getResourceFromName( "runcode" ) then
		return false
	end

	local result, numAffectedRows, _, err = executePoll( str, ... )
	if result == false then
		return false, err
	end
	return numAffectedRows
end
