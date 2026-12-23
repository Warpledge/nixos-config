// FastEvents 1.20-26.10.1 by nutant (LGPL 3.0), decompiled and changed: a call site's
// cache was written field by field without a lock, so world generation threads reaching
// the same one together crashed the game. Changed: lookup, store, originalOf, clear,
// matches, Holder, and one AUDIT log line in peek.
package io.github.nutant.fastevents;

import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Consumer;
import net.jodah.typetools.TypeResolver;
import net.jodah.typetools.TypeResolver.Unknown;
import net.minecraftforge.eventbus.ASMEventHandler;
import net.minecraftforge.eventbus.EventBus;
import net.minecraftforge.eventbus.ListenerList;
import net.minecraftforge.eventbus.api.Event;
import net.minecraftforge.eventbus.api.EventListenerHelper;
import net.minecraftforge.eventbus.api.EventPriority;
import net.minecraftforge.eventbus.api.GenericEvent;
import net.minecraftforge.eventbus.api.IEventBus;
import net.minecraftforge.eventbus.api.IEventBusInvokeDispatcher;
import net.minecraftforge.eventbus.api.IEventListener;
import net.minecraftforge.eventbus.api.IGenericEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import sun.misc.Unsafe;

public final class FastDispatch {
   static final IEventListener[] EMPTY = new IEventListener[0];
   static final boolean AUDIT = Boolean.getBoolean("fastevents.audit");
   static final boolean DIAG = Boolean.getBoolean("fastevents.diag");
   private static final Logger LOGGER = LogManager.getLogger("FastEvents");
   private static final ArrayList<FastDispatch.Holder> HOLDERS = new ArrayList<>();
   private static final ConcurrentHashMap<FastDispatch.Key, FastDispatch.Entry> DISPATCHERS = new ConcurrentHashMap<>();
   private static volatile boolean anyCached;
   private static final ConcurrentHashMap<Object, List<FastDispatch.Registration>> REGISTERED = new ConcurrentHashMap<>();

   private FastDispatch() {
   }

   public static FastDispatch.Holder holder() {
      FastDispatch.Holder holder = new FastDispatch.Holder();
      synchronized (HOLDERS) {
         HOLDERS.add(holder);
         return holder;
      }
   }

   public static boolean hasListeners(IEventBus bus, Class<? extends Event> type, FastDispatch.Holder holder) {
      Dispatcher dispatcher = lookup(holder, type);
      if (dispatcher == null) {
         dispatcher = resolveForType(bus, type, holder);
         if (dispatcher == null) {
            return true;
         }
      }

      return dispatcher != Dispatcher.EMPTY;
   }

   public static boolean post(IEventBus bus, Event event, FastDispatch.Holder holder) {
      Dispatcher dispatcher = peek(bus, event, holder);
      if (dispatcher == null) {
         return bus.post(event);
      } else {
         try {
            return dispatcher.dispatchAndCancelled(event);
         } catch (Dispatcher.Failure var5) {
            handleException(bus, event, holder, dispatcher, var5);
            return false;
         }
      }
   }

   public static void postVoid(IEventBus bus, Event event, FastDispatch.Holder holder) {
      Dispatcher dispatcher = peek(bus, event, holder);
      if (dispatcher == null) {
         bus.post(event);
      } else {
         try {
            dispatcher.dispatch(event);
         } catch (Dispatcher.Failure var5) {
            handleException(bus, event, holder, dispatcher, var5);
         }
      }
   }

   public static boolean postWrapped(IEventBus bus, Event event, IEventBusInvokeDispatcher invoker, FastDispatch.Holder holder) {
      Dispatcher dispatcher = peek(bus, event, holder);
      if (dispatcher == null) {
         return bus.post(event, invoker);
      } else {
         try {
            return dispatcher.dispatchAndCancelled(event, invoker);
         } catch (Dispatcher.Failure var6) {
            handleException(bus, event, holder, dispatcher, var6);
            return false;
         }
      }
   }

   private static Dispatcher peek(IEventBus bus, Event event, FastDispatch.Holder holder) {
      Class<?> type = event.getClass();
      Dispatcher dispatcher = lookup(holder, type);
      if (dispatcher == null) {
         dispatcher = resolve(bus, event, holder);
      } else if (AUDIT) {
         dispatcher = audit(bus, event, holder, dispatcher);
      }

      return dispatcher;
   }

   private static Dispatcher lookup(FastDispatch.Holder holder, Class<?> type) {
      FastDispatch.Holder cache = holder.cache;
      if (cache != null) {
         Class<?>[] types = cache.types;

         for (int i = 0; i < types.length; i++) {
            if (types[i] == type) {
               return cache.dispatchers[i];
            }
         }
      }

      return null;
   }

   private static void store(FastDispatch.Holder holder, Class<?> type, IEventListener[] original, Dispatcher dispatcher) {
      synchronized (holder) {
         FastDispatch.Holder old = holder.cache;
         int had = old == null ? 0 : old.types.length;
         int at = 0;

         while (at < had && old.types[at] != type) {
            at++;
         }

         int size = Math.max(had, at + 1);
         FastDispatch.Holder made = new FastDispatch.Holder();
         made.types = had == 0 ? new Class[size] : Arrays.copyOf(old.types, size);
         made.originals = had == 0 ? new IEventListener[size][] : Arrays.copyOf(old.originals, size);
         made.dispatchers = had == 0 ? new Dispatcher[size] : Arrays.copyOf(old.dispatchers, size);
         made.types[at] = type;
         made.originals[at] = original;
         made.dispatchers[at] = dispatcher;
         holder.cache = made;
      }
   }

   private static IEventListener[] originalOf(FastDispatch.Holder holder, Dispatcher dispatcher) {
      FastDispatch.Holder cache = holder.cache;
      if (cache != null) {
         for (int i = 0; i < cache.types.length; i++) {
            if (cache.dispatchers[i] == dispatcher && cache.originals[i] != null) {
               return cache.originals[i];
            }
         }
      }

      return EMPTY;
   }

   private static void handleException(IEventBus bus, Event event, FastDispatch.Holder holder, Dispatcher dispatcher, Dispatcher.Failure failure) {
      if (bus instanceof EventBus impl) {
         impl.handleException(impl, event, originalOf(holder, dispatcher), failure.index, failure.getCause());
      }

      FastDispatch.<RuntimeException>sneakyThrow(failure.getCause());
   }

   static <T extends Throwable> void sneakyThrow(Throwable throwable) throws T {
      throw (T)throwable;
   }

   public static <T extends Event> void addListener(IEventBus bus, Consumer<T> consumer) {
      addListener(bus, EventPriority.NORMAL, false, consumer);
   }

   public static <T extends Event> void addListener(IEventBus bus, EventPriority priority, Consumer<T> consumer) {
      addListener(bus, priority, false, consumer);
   }

   public static <T extends Event> void addListener(IEventBus bus, EventPriority priority, boolean receiveCancelled, Consumer<T> consumer) {
      Class<T> eventType = resolveType(consumer);
      if (eventType == null) {
         bus.addListener(priority, receiveCancelled, consumer);
      } else {
         addListener(bus, priority, receiveCancelled, eventType, consumer);
      }
   }

   public static <T extends Event> void addListener(IEventBus bus, EventPriority priority, boolean receiveCancelled, Class<T> eventType, Consumer<T> consumer) {
      if (optimizable(bus, eventType)) {
         int id = busId(bus);
         if (id >= 0) {
            ListenerList list = EventListenerHelper.getListenerList(eventType);
            FastDispatch.ConsumerListener<T> listener = new FastDispatch.ConsumerListener<>(consumer, receiveCancelled);
            list.register(id, priority, listener);
            REGISTERED.computeIfAbsent(consumer, key -> Collections.synchronizedList(new ArrayList<>(2)))
               .add(new FastDispatch.Registration(list, eventType, listener));
            invalidateClass(eventType, id);
            return;
         }
      }

      bus.addListener(priority, receiveCancelled, eventType, consumer);
   }

   public static <T extends GenericEvent<? extends F>, F> void addGenericListener(IEventBus bus, Class<F> filter, Consumer<T> consumer) {
      addGenericListener(bus, filter, EventPriority.NORMAL, false, consumer);
   }

   public static <T extends GenericEvent<? extends F>, F> void addGenericListener(IEventBus bus, Class<F> filter, EventPriority priority, Consumer<T> consumer) {
      addGenericListener(bus, filter, priority, false, consumer);
   }

   public static <T extends GenericEvent<? extends F>, F> void addGenericListener(
      IEventBus bus, Class<F> filter, EventPriority priority, boolean receiveCancelled, Consumer<T> consumer
   ) {
      Class<T> eventType = resolveType(consumer);
      if (eventType == null) {
         bus.addGenericListener(filter, priority, receiveCancelled, consumer);
      } else {
         addGenericListener(bus, filter, priority, receiveCancelled, eventType, consumer);
      }
   }

   public static <T extends GenericEvent<? extends F>, F> void addGenericListener(
      IEventBus bus, Class<F> filter, EventPriority priority, boolean receiveCancelled, Class<T> eventType, Consumer<T> consumer
   ) {
      if (optimizable(bus, eventType)) {
         int id = busId(bus);
         if (id >= 0) {
            ListenerList list = EventListenerHelper.getListenerList(eventType);
            FastDispatch.ConsumerListener<T> listener = new FastDispatch.ConsumerListener(consumer, receiveCancelled, filter);
            list.register(id, priority, listener);
            REGISTERED.computeIfAbsent(consumer, key -> Collections.synchronizedList(new ArrayList<>(2)))
               .add(new FastDispatch.Registration(list, eventType, listener));
            invalidateClass(eventType, id);
            return;
         }
      }

      bus.addGenericListener(filter, priority, receiveCancelled, eventType, consumer);
   }

   public static void unregister(IEventBus bus, Object object) {
      List<FastDispatch.Registration> ours = REGISTERED.remove(object);
      if (ours != null) {
         int id = busId(bus);
         if (id >= 0) {
            for (FastDispatch.Registration registration : ours) {
               registration.list.unregister(id, registration.listener);
               invalidateClass(registration.type, id);
            }
         }
      }

      bus.unregister(object);
   }

   private static <T extends Event> Class<T> resolveType(Consumer<T> consumer) {
      try {
         Class<?> type = TypeResolver.resolveRawArgument(Consumer.class, consumer.getClass());
         return (Class<T>)(type != null && type != Unknown.class ? type : null);
      } catch (Throwable var2) {
         return null;
      }
   }

   private static void report(Class<? extends Event> type, IEventListener[] listeners) {
      for (IEventListener listener : listeners) {
         if (listener != null
            && !(listener instanceof EventPriority)
            && !(listener instanceof FastDispatch.ConsumerListener)
            && !(listener instanceof FastDispatch.DirectListener)) {
            LOGGER.warn(
               "[FastEvents] listener {} ({}) on {} was registered through a non-rewritten call site",
               listener.listenerName(),
               listener.getClass().getName(),
               type.getName()
            );
         }
      }
   }

   private static boolean optimizable(IEventBus bus, Class<?> eventType) {
      return FastDispatch.Access.OK && eventType != Event.class && bus instanceof EventBus;
   }

   public static void invalidate() {
      if (anyCached) {
         synchronized (HOLDERS) {
            for (FastDispatch.Holder holder : HOLDERS) {
               clear(holder);
            }
         }

         DISPATCHERS.clear();
      }
   }

   static void invalidateClass(Class<?> type, int busId) {
      if (anyCached) {
         synchronized (HOLDERS) {
            for (FastDispatch.Holder holder : HOLDERS) {
               if (matches(holder, type)) {
                  clear(holder);
               }
            }
         }

         DISPATCHERS.keySet().removeIf(key -> key.busId == busId && type.isAssignableFrom(key.type));
      }
   }

   private static void clear(FastDispatch.Holder holder) {
      synchronized (holder) {
         holder.cache = null;
      }
   }

   private static boolean matches(FastDispatch.Holder holder, Class<?> type) {
      FastDispatch.Holder cache = holder.cache;
      if (cache != null) {
         for (Class<?> cached : cache.types) {
            if (type.isAssignableFrom(cached)) {
               return true;
            }
         }
      }

      return false;
   }

   private static Dispatcher resolve(IEventBus bus, Event event, FastDispatch.Holder holder) {
      if (isShutdown(bus)) {
         return null;
      } else {
         int id = busId(bus);
         return id < 0 ? null : resolve(bus, (Class<? extends Event>)event.getClass(), id, event.getListenerList().getListeners(id), holder);
      }
   }

   private static Dispatcher resolveForType(IEventBus bus, Class<? extends Event> type, FastDispatch.Holder holder) {
      if (isShutdown(bus)) {
         return null;
      } else {
         int id = busId(bus);
         return id < 0 ? null : resolve(bus, type, id, EventListenerHelper.getListenerList(type).getListeners(id), holder);
      }
   }

   private static Dispatcher resolve(IEventBus bus, Class<? extends Event> type, int id, IEventListener[] original, FastDispatch.Holder holder) {
      FastDispatch.Key key = new FastDispatch.Key(type, id);
      FastDispatch.Entry entry = DISPATCHERS.get(key);
      if (entry == null || entry.original != original) {
         synchronized (DISPATCHERS) {
            entry = DISPATCHERS.get(key);
            if (entry == null || entry.original != original) {
               IEventListener[] flattened = FastDispatch.Flatten.apply(original);
               if (DIAG) {
                  report(type, flattened);
               }

               entry = new FastDispatch.Entry(original, DispatchGen.create(type, flattened));
               DISPATCHERS.put(key, entry);
            }
         }
      }

      store(holder, type, original, entry.dispatcher);
      anyCached = true;
      return entry.dispatcher;
   }

   private static Dispatcher audit(IEventBus bus, Event event, FastDispatch.Holder holder, Dispatcher cached) {
      int id = busId(bus);
      IEventListener[] original = originalOf(holder, cached);
      if (original.length == 0) {
         return cached;
      } else {
         IEventListener[] current = event.getListenerList().getListeners(id);
         if (current != original) {
            LOGGER.error(
               "[FastEvents] stale listener array for {} ({} -> {}); late registration detected", event.getClass().getName(), original.length, current.length
            );
            Dispatcher fresh = resolve(bus, event, holder);
            return fresh == null ? cached : fresh;
         } else {
            return cached;
         }
      }
   }

   private static int busId(IEventBus bus) {
      return FastDispatch.Access.OK && bus instanceof EventBus impl
         ? FastDispatch.Access.UNSAFE.getInt(impl, FastDispatch.Access.BUSID)
         : FastDispatch.Probe.probe(bus);
   }

   static boolean isShutdown(IEventBus bus) {
      if (FastDispatch.Access.OK && bus instanceof EventBus impl && FastDispatch.Access.UNSAFE.getBooleanVolatile(impl, FastDispatch.Access.SHUTDOWN)) {
         return true;
      }

      return false;
   }

   public static int debugGenericSteps() {
      return DispatchGen.GENERIC_STEPS.get();
   }

   public static int debugDispatchers() {
      return DISPATCHERS.size();
   }

   static final class Access {
      static final Unsafe UNSAFE;
      static final long BUSID;
      static final long SHUTDOWN;
      static final long ASM_HANDLER;
      static final long ASM_FILTER;
      static final long ASM_SUBINFO;
      static final boolean OK;
      static final boolean FLATTEN_OK;

      static {
         long busId = -1L;
         long shutdown = -1L;
         long handler = -1L;
         long filter = -1L;
         long subInfo = -1L;

         Unsafe unsafe;
         try {
            Field field = Unsafe.class.getDeclaredField("theUnsafe");
            field.setAccessible(true);
            unsafe = (Unsafe)field.get(null);
            busId = unsafe.objectFieldOffset(EventBus.class.getDeclaredField("busID"));
            shutdown = unsafe.objectFieldOffset(EventBus.class.getDeclaredField("shutdown"));
            handler = unsafe.objectFieldOffset(ASMEventHandler.class.getDeclaredField("handler"));
            filter = unsafe.objectFieldOffset(ASMEventHandler.class.getDeclaredField("filter"));
            subInfo = unsafe.objectFieldOffset(ASMEventHandler.class.getDeclaredField("subInfo"));
         } catch (Throwable var12) {
            unsafe = null;
         }

         UNSAFE = unsafe;
         BUSID = unsafe == null ? -1L : busId;
         SHUTDOWN = unsafe == null ? -1L : shutdown;
         ASM_HANDLER = unsafe == null ? -1L : handler;
         ASM_FILTER = unsafe == null ? -1L : filter;
         ASM_SUBINFO = unsafe == null ? -1L : subInfo;
         OK = unsafe != null && BUSID >= 0L && SHUTDOWN >= 0L;
         FLATTEN_OK = unsafe != null && ASM_HANDLER >= 0L && ASM_FILTER >= 0L && ASM_SUBINFO >= 0L;
      }
   }

   static final class ConsumerListener<T extends Event> implements IEventListener {
      final Consumer<T> consumer;
      final boolean receiveCancelled;
      final Object filter;

      ConsumerListener(Consumer<T> consumer, boolean receiveCancelled) {
         this(consumer, receiveCancelled, null);
      }

      ConsumerListener(Consumer<T> consumer, boolean receiveCancelled, Object filter) {
         this.consumer = consumer;
         this.receiveCancelled = receiveCancelled;
         this.filter = filter;
      }

      public void invoke(Event event) {
         if (this.receiveCancelled || !event.isCancelable() || !event.isCanceled()) {
            if (this.filter == null || this.filter == ((IGenericEvent)event).getGenericType()) {
               this.consumer.accept((T)event);
            }
         }
      }

      public String listenerName() {
         return this.consumer.getClass().getName();
      }
   }

   static final class DirectListener implements IEventListener {
      final IEventListener target;
      final Object filter;
      final String name;
      final boolean receiveCancelled;
      final ASMEventHandler original;

      DirectListener(IEventListener target, String name, boolean receiveCancelled, Object filter, ASMEventHandler original) {
         this.target = target;
         this.name = name;
         this.receiveCancelled = receiveCancelled;
         this.filter = filter;
         this.original = original;
      }

      static FastDispatch.DirectListener of(ASMEventHandler handler) {
         try {
            Object target = FastDispatch.Access.UNSAFE.getObject(handler, FastDispatch.Access.ASM_HANDLER);
            Object subInfo = FastDispatch.Access.UNSAFE.getObject(handler, FastDispatch.Access.ASM_SUBINFO);
            if (target instanceof IEventListener listener && subInfo instanceof SubscribeEvent info) {
               Object filter = FastDispatch.Access.UNSAFE.getObject(handler, FastDispatch.Access.ASM_FILTER);
               return new FastDispatch.DirectListener(listener, handler.toString(), info.receiveCanceled(), filter, handler);
            }

            return null;
         } catch (Throwable var6) {
            return null;
         }
      }

      public void invoke(Event event) {
         if (this.filter != null) {
            this.original.invoke(event);
         } else if (this.receiveCancelled || !event.isCancelable() || !event.isCanceled()) {
            this.target.invoke(event);
         }
      }

      public String listenerName() {
         return this.name;
      }
   }

   static final class Entry {
      final IEventListener[] original;
      final Dispatcher dispatcher;

      Entry(IEventListener[] original, Dispatcher dispatcher) {
         this.original = original;
         this.dispatcher = dispatcher;
      }
   }

   static final class Flatten {
      static IEventListener[] apply(IEventListener[] src) {
         if (!FastDispatch.Access.FLATTEN_OK) {
            return src;
         } else {
            IEventListener[] dst = null;

            for (int i = 0; i < src.length; i++) {
               IEventListener direct = src[i];
               if (direct instanceof ASMEventHandler) {
                  ASMEventHandler handler = (ASMEventHandler)direct;
                  FastDispatch.DirectListener directx = FastDispatch.DirectListener.of(handler);
                  if (directx != null) {
                     if (dst == null) {
                        dst = (IEventListener[])src.clone();
                     }

                     dst[i] = directx;
                  }
               }
            }

            return dst == null ? src : dst;
         }
      }
   }

   public static final class Holder {
      // Holds what this call site has resolved; replaced whole, never changed in place.
      volatile FastDispatch.Holder cache;
      // Set only on the instance another holder's cache points at.
      Class<?>[] types;
      IEventListener[][] originals;
      Dispatcher[] dispatchers;
   }

   static final class Key {
      final Class<?> type;
      final int busId;

      Key(Class<?> type, int busId) {
         this.type = type;
         this.busId = busId;
      }

      @Override
      public boolean equals(Object other) {
         if (other instanceof FastDispatch.Key key && key.type == this.type && key.busId == this.busId) {
            return true;
         }

         return false;
      }

      @Override
      public int hashCode() {
         return this.type.hashCode() * 31 + this.busId;
      }
   }

   private static final class Probe extends Event {
      private static final Object LOCK = new Object();
      private static final FastDispatch.Probe INSTANCE = new FastDispatch.Probe();
      private static volatile int captured = -1;
      private static final ListenerList CAPTURE = new ListenerList() {
         public IEventListener[] getListeners(int id) {
            FastDispatch.Probe.captured = id;
            return FastDispatch.EMPTY;
         }
      };

      public ListenerList getListenerList() {
         return CAPTURE;
      }

      public boolean isCancelable() {
         return false;
      }

      static int probe(IEventBus bus) {
         synchronized (LOCK) {
            captured = -1;

            try {
               bus.post(INSTANCE);
            } catch (Throwable var4) {
               return -1;
            }

            return captured;
         }
      }
   }

   static final class Registration {
      final ListenerList list;
      final Class<?> type;
      final IEventListener listener;

      Registration(ListenerList list, Class<?> type, IEventListener listener) {
         this.list = list;
         this.type = type;
         this.listener = listener;
      }
   }
}
