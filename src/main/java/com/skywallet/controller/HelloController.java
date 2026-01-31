package com.skywallet.controller;

import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

// Old method or alternative
//@Controller
//public class HelloController {
//
//    @RequestMapping("/")
//    @ResponseBody
//    public String greet() {
//        return "Frucx Server Corp.";
//    }
//}

@RestController
public class HelloController {

    @RequestMapping("/")
    public String greet() {
        return "Frucx Server Corp.";
    }

    @RequestMapping("/about")
    public String about() {
        return "About us";
    }
}
