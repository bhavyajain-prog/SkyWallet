package com.skywallet;

import com.skywallet.demo.ApplicationComponentDemo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.ApplicationContext;

@SpringBootApplication
public class SkyWalletApplication {

	public static void main(String[] args) {
		ApplicationContext context = SpringApplication.run(SkyWalletApplication.class, args);
	}

}


/* prompt:
how do I start building a spring project, I have every doc I need, but zero knowledge on how to build one, here's the stuff I need:
1. database in PostgreSQL
2. back-end in spring (REST) and this should be done step by step, which will help me learn too, first start by giving me instructions and basic knowledge
3. frontend not decided yet
 */
