import android.os.SystemClock;
import android.view.InputDevice;
import android.view.InputEvent;
import android.view.MotionEvent;
import java.lang.reflect.Method;

/** Shell-only native two-pointer injector for the task-owned Android emulator. */
public final class Android0171NativeTouch {
    private static Object manager;
    private static Method inject;
    private static long downTime;
    private static final MotionEvent.PointerProperties[] properties = new MotionEvent.PointerProperties[2];
    private static final MotionEvent.PointerCoords[] coords = new MotionEvent.PointerCoords[2];

    private static void send(int action, int count, float x1, float y1, float x2, float y2) throws Exception {
        coords[0].x=x1; coords[0].y=y1; coords[1].x=x2; coords[1].y=y2;
        MotionEvent event=MotionEvent.obtain(downTime,SystemClock.uptimeMillis(),action,count,properties,coords,0,0,1f,1f,0,0,InputDevice.SOURCE_TOUCHSCREEN,0);
        boolean accepted=(Boolean)inject.invoke(manager,event,2);
        event.recycle();
        if (!accepted) throw new IllegalStateException("Native touch injection rejected");
    }

    public static void main(String[] args) throws Exception {
        if (args.length!=8) throw new IllegalArgumentException("Expected x1 y1 x2 y2 endX1 endY1 endX2 endY2");
        Class<?> type;
        try { type=Class.forName("android.hardware.input.InputManagerGlobal"); }
        catch (ClassNotFoundException olderAndroid) { type=Class.forName("android.hardware.input.InputManager"); }
        manager=type.getDeclaredMethod("getInstance").invoke(null);
        inject=type.getMethod("injectInputEvent",InputEvent.class,int.class);
        for (int i=0;i<2;i++) {
            properties[i]=new MotionEvent.PointerProperties(); properties[i].id=i; properties[i].toolType=MotionEvent.TOOL_TYPE_FINGER;
            coords[i]=new MotionEvent.PointerCoords(); coords[i].pressure=1f; coords[i].size=1f;
        }
        float[] p=new float[8]; for (int i=0;i<8;i++) p[i]=Float.parseFloat(args[i]);
        downTime=SystemClock.uptimeMillis();
        send(MotionEvent.ACTION_DOWN,1,p[0],p[1],p[2],p[3]);
        send(MotionEvent.ACTION_POINTER_DOWN|(1<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),2,p[0],p[1],p[2],p[3]);
        for (int step=1;step<=30;step++) {
            float t=step/30f;
            send(MotionEvent.ACTION_MOVE,2,p[0]+(p[4]-p[0])*t,p[1]+(p[5]-p[1])*t,p[2]+(p[6]-p[2])*t,p[3]+(p[7]-p[3])*t);
            SystemClock.sleep(16);
        }
        send(MotionEvent.ACTION_POINTER_UP|(1<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),2,p[4],p[5],p[6],p[7]);
        send(MotionEvent.ACTION_UP,1,p[4],p[5],p[6],p[7]);
        System.out.println("ANDROID_0171_NATIVE_TOUCH PASS: 34 touchscreen events, two pointers");
    }
}
