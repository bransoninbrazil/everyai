// MultitouchSupport.framework（私有框架）的触点结构，按社区逆向的布局定义
#pragma once

typedef struct { float x, y; } MTPoint;
typedef struct { MTPoint pos, vel; } MTVector;

typedef struct {
    int frame;
    double timestamp;
    int identifier;
    int state;        // 1..7，4 = 正在接触
    int fingerId;
    int handId;
    MTVector normalized; // 0..1，y 轴向上
    float size;
    int zero1;
    float angle;
    float majorAxis;
    float minorAxis;
    MTVector absolute;
    int zero2;
    int zero3;
    float density;
} MTTouch;

typedef void *MTDeviceRef;
typedef int (*MTContactCallback)(MTDeviceRef device, const MTTouch *touches, int numTouches, double timestamp, int frame);
