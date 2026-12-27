--!strict

local FIRST_RETRY = 0.25
local MAX_RETRY = 4
local SUCCESS_DELAY = 0.5

local Patrol = {}
Patrol.__index = Patrol

type State = {
	_target: number?,
	_lastTicket: number,
	_pending: number?,
	_readyAt: number?,
	_retryDelay: number,
	_destroyed: boolean,
}

export type Patrol = typeof(setmetatable({} :: State, Patrol))

function Patrol.new(): Patrol
	local state: State = {
		_target = nil,
		_lastTicket = 0,
		_pending = nil,
		_readyAt = nil,
		_retryDelay = FIRST_RETRY,
		_destroyed = false,
	}
	return setmetatable(state, Patrol)
end

function Patrol.setTarget(self: Patrol, id: number?)
	if self._destroyed or self._target == id then
		return
	end

	self._target = id
	self._pending = nil
	self._readyAt = nil
	self._retryDelay = FIRST_RETRY
	-- Keep the ticket counter across changes, including A -> B -> A.
end

function Patrol.start(self: Patrol, now: number): number?
	if self._destroyed or self._target == nil or self._pending ~= nil then
		return nil
	end
	local readyAt = self._readyAt
	if readyAt ~= nil and now < readyAt then
		return nil
	end

	self._lastTicket += 1
	self._pending = self._lastTicket
	return self._lastTicket
end

function Patrol.finish(self: Patrol, ticket: number, now: number, success: boolean): boolean
	if self._destroyed or self._pending ~= ticket then
		return false
	end
	self._pending = nil

	if success then
		self._readyAt = now + SUCCESS_DELAY
		self._retryDelay = FIRST_RETRY
	else
		self._readyAt = now + self._retryDelay
		self._retryDelay = math.min(self._retryDelay * 2, MAX_RETRY)
	end
	return success
end

function Patrol.destroy(self: Patrol)
	self._destroyed = true
	self._pending = nil
	self._target = nil
end

return Patrol
