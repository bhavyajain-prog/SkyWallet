package com.skywallet.demo;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;

@Component
public class ApplicationComponentDemo {

    // Method 1 - Field injection
    @Autowired
    @Qualifier("subComponent2")
    private LayeredComponent component;

    // Method 2 - Constructor injection
//    public ApplicationComponentDemo(SecondLayerComponent component) {
//        this.component = component;
//    }

    // Method 3
//    @Autowired
//    public void setComponent(SubComponent1 component) {
//        this.component = component;
//    }

    public void run() {
        System.out.println("Running!");
        component.subTask(1);
    }
}
