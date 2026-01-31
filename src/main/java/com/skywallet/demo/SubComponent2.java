package com.skywallet.demo;

import org.springframework.stereotype.Component;

@Component
//@Primary
public class SubComponent2 implements LayeredComponent {
    public void subTask(int taskId) {
        System.out.println("Performing task with v2 implementation " + taskId);
    }
}
