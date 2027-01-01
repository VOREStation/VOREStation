/atom
	var/tmp/list/observer_events

/atom/Destroy()
	var/list/destroy_listeners = get_listener_list_from_event(OBSERVER_EVENT_DESTROY)
	if(destroy_listeners)
		for(var/destroy_listener in destroy_listeners)
			call(destroy_listener, destroy_listeners[destroy_listener])(src)

	for(var/list/listeners in observer_events)
		listeners.Cut()

	return ..()

/atom/proc/register(event, procOwner, proc_call)
	var/list/listeners = get_listener_list_from_event(event)
	listeners[procOwner] = proc_call

/atom/proc/unregister(event, procOwner)
	var/list/listeners = get_listener_list_from_event(event)
	listeners -= procOwner

/atom/proc/get_listener_list_from_event(observer_event)
	if(!observer_events) observer_events = list()
	var/list/listeners = observer_events[observer_event]
	if(!listeners)
		listeners = list()
		observer_events[observer_event] = listeners
	return listeners
