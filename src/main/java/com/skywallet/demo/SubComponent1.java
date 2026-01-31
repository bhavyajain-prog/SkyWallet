package com.skywallet.demo;

import org.springframework.stereotype.Component;

@Component
public class SubComponent1 implements LayeredComponent {
    public void subTask(int taskId) {
        System.out.println("Performing task " + taskId);
    }
}
