import 'package:flutter/material.dart';
import 'package:herbify_app/main.dart';
import 'package:herbify_app/screens/signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class loginApp extends StatefulWidget {
  const loginApp({super.key});

  @override
  State<loginApp> createState() => _loginAppState();
}

class _loginAppState extends State<loginApp> {

  bool visibility = true;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  popUpMessage(String message , Color color ){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:Text(message),
        backgroundColor:color,
        behavior:SnackBarBehavior.floating,
        shape:const RoundedRectangleBorder(
          borderRadius:BorderRadius.all(Radius.circular(10))
        ),
        duration:const Duration(
          seconds:3
        ),
        showCloseIcon:true
      )
    );
  }

  Future <void> signIn() async{
    showDialog(
      barrierDismissible:false,
      context:context,
      builder:(BuildContext context){
        return const Center(
          child:CircularProgressIndicator(
            color:Colors.green
          )
        );
      }
    );
    try{
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email:emailController.text.trim(),
        password:passwordController.text
      );
      Navigator.of(context).pop();
      popUpMessage('Login Successful', Colors.green);
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(
      //     content:Text('Login Successful'),
      //     behavior:SnackBarBehavior.floating,
      //     backgroundColor:Colors.green,
      //     shape:RoundedRectangleBorder(
      //       borderRadius:BorderRadius.all(Radius.circular(10))
      //     ),
      //     duration:Duration(
      //       milliseconds:300
      //     ),
      //     showCloseIcon:true
      //   ),
      // );
      Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(context)=>MainShell()),
          (route)=>false
      );
    }catch(e){
      Navigator.of(context).pop();
      popUpMessage('Login failed\n Error:$e', Colors.red);
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content:Text('Login failed\n Error:$e'),
      //     backgroundColor:Colors.red,
      //     behavior:SnackBarBehavior.floating,
      //     shape:const RoundedRectangleBorder(
      //       borderRadius:BorderRadius.all(Radius.circular(10))
      //     ),
      //     duration:const Duration(
      //       milliseconds:300
      //     ),
      //     showCloseIcon:true
      //   )
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:true,
      body:SafeArea(
        child:SingleChildScrollView(
          physics:const ScrollPhysics(),
          child: Center(
            child:Column(
              mainAxisAlignment:MainAxisAlignment.center,
              children: [
                const Text('Sign in',
                  style:TextStyle(
                    fontSize:40,
                    fontWeight:FontWeight.bold
                  )
                ),
                Container(
                  width:MediaQuery.of(context).size.width * 0.95,
                  height:MediaQuery.of(context).size.height * 0.5,
                  decoration:const BoxDecoration(
                    // color:Colors.white,
                    borderRadius:BorderRadius.all(
                      Radius.circular(20)
                    ),
                  ),
                  child:Padding(
                    padding:const EdgeInsets.all(10),
                    child:Form(
                      key:_formKey,
                      child: Column(
                        mainAxisAlignment:MainAxisAlignment.start,
                        crossAxisAlignment:CrossAxisAlignment.stretch,
                        children:[

                          //Email TextFormField
                          TextFormField(
                            controller:emailController,
                            decoration:const InputDecoration(
                              prefixIcon:Icon(
                                Icons.email_rounded,
                              ),
                              labelText:'Email',
                              hintText:'Enter your email',
                              border:OutlineInputBorder(
                                borderRadius:BorderRadius.all(
                                  Radius.circular(20)
                                )
                              )
                            )
                          ),
                          SizedBox(height:MediaQuery.of(context).size.height * 0.02),

                          //Password TextFormField
                          TextFormField(
                            controller:passwordController,
                            obscureText:visibility,
                            decoration:InputDecoration(
                              prefixIcon:const Icon(
                                Icons.password_rounded
                              ),
                              suffixIcon:IconButton(
                                onPressed:(){
                                  setState((){
                                    visibility = !visibility;
                                  });
                                },
                                icon:Icon(
                                  visibility? Icons.visibility : Icons.visibility_off_rounded
                                )
                              ),
                              labelText:'Password',
                              hintText:'Enter your password',
                              border:const OutlineInputBorder(
                                borderRadius:BorderRadius.all(
                                  Radius.circular(20)
                                )
                              )
                            )
                          ),

                          SizedBox(height:MediaQuery.of(context).size.height * 0.06),

                          //SignIn Button
                          ElevatedButton(
                            onPressed:(){
                              if(emailController.text.trim().isEmpty){
                                popUpMessage('Email can\'t be empty', Colors.red);
                              }else if(passwordController.text.isEmpty){
                                popUpMessage('Password can\'t be empty', Colors.red);
                              }else{
                                signIn();
                              }
                            },
                            child:const Text('Sign in')
                          ),
                          SizedBox(height:MediaQuery.of(context).size.height * 0.05),

                          //Divider
                          const Row(
                            children:[
                              Expanded(
                                child:Divider(
                                  indent:10,
                                  endIndent:10
                                )
                              ),
                              Text('Or'),
                              Expanded(
                                child:Divider(
                                  indent:10,
                                  endIndent:10
                                )
                              )
                            ]
                          ),

                           Row(
                            mainAxisAlignment:MainAxisAlignment.center,
                            children:[
                              const Text('Don\'t have an account?'),
                              TextButton(
                                onPressed:(){
                                  Navigator.push(context,MaterialPageRoute(builder:(context)=>signUpApp()));
                                },
                                child:const Text('Create new')
                              )
                            ]
                          )
                        ]
                      ),
                    )
                  )
                ),
              ],
            )
          ),
        )
      )
    );
  }
}
