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

local enabled = false

local DB_CONFIG = {
	type = "mysql", -- "mysql" o "sqlite"

	-- Configuración SQLite (usada si type == "sqlite")
	sqlitePath = "foro.db", -- Se guarda en resources/sqlforo/foro.db

	-- Configuración MySQL / MariaDB (usada si type == "mysql")
	host = "127.0.0.1",
	port = 3306,
	dbname = "NOMBRE_DB",
	user = "USUARIO_DB",
	password = "CLAVE_DB",
	socket = "", -- Opcional en Linux, ej: "/var/lib/mysql/mysql.sock"
	charset = "utf8mb4",

	options = "autoreconnect=1;batch=1;share=1;log=1",
}

local connection = nil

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
			outputDebugString( "[sqlforo] Conectado correctamente a SQLite (" .. tostring( DB_CONFIG.sqlitePath ) .. ").", 3 )
			return true
		else
			outputDebugString( "[sqlforo] Error al conectar con SQLite (" .. tostring( DB_CONFIG.sqlitePath ) .. ").", 1 )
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
			outputDebugString( "[sqlforo] Conectado correctamente a MySQL (" .. tostring( DB_CONFIG.dbname ) .. ").", 3 )
			return true
		else
			outputDebugString( "[sqlforo] Error al conectar con MySQL.", 1 )
			return false
		end
	else
		outputDebugString( "[sqlforo] Tipo de base de datos no soportado: '" .. tostring( dbType ) .. "'. Use 'mysql' o 'sqlite'.", 1 )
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
	if not enabled then
		return false
	end
	if not connection or not isElement( connection ) then
		return connect( )
	end
	return true
end

addEventHandler( "onResourceStart", resourceRoot,
	function( )
		if enabled == true then
			if not connect( ) then
				cancelEvent( true, "Database failed to connect." )
			end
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
		return false, nil, nil, "Database disabled or not connected"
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
