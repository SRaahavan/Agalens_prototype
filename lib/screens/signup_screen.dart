import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class signUpApp extends StatefulWidget {
  const signUpApp({super.key});

  @override
  State<signUpApp> createState() => _signUpAppState();
}

class _signUpAppState extends State<signUpApp> {

  bool visibility = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confController = TextEditingController();

  popUpMessage(String message, Color color){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:Text(message),
        backgroundColor:color,
        behavior:SnackBarBehavior.floating,
        duration:const Duration(
          seconds:3
        ),
        shape:const RoundedRectangleBorder(
          borderRadius:BorderRadius.all(
            Radius.circular(20)
          )
        ),
        showCloseIcon:true
      )
    );
  }

  Future <void> signUp() async{
    showDialog(
      barrierDismissible:false,
      context:context,
      builder:(BuildContext context)=>const Center(
        child:CircularProgressIndicator(
          color:Colors.green
        )
      )
    );
    try{
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email:_emailController.text.trim(),
        password:_passController.text
      );
      String userId = userCredential.user!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set({
        'name' : _userController.text.trim(),
        'email' : _emailController.text.trim()
      });
      Navigator.of(context).pop();
      popUpMessage('Account created Successfully.',Colors.green);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder:(context)=>const loginApp()
        ),
          (route)=>false
      );
    }catch(e){
      Navigator.of(context).pop();
      popUpMessage('Error:Account creation failed.\n $e', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:true,
      appBar:AppBar(
        automaticallyImplyLeading:true,
        title:const Text('Create New Account',
          style:TextStyle(
            fontWeight:FontWeight.bold,
          )
        ),
        centerTitle:true,
      ),
      body:SafeArea(
        child:SingleChildScrollView(
          physics:const NeverScrollableScrollPhysics(),
          child: Form(
            key:_formKey,
            child:Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisAlignment:MainAxisAlignment.start,
                crossAxisAlignment:CrossAxisAlignment.stretch,
                children:[

                  //UserName
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical:10),
                    child: TextFormField(
                      controller:_userController,
                      validator:(value){
                        if(value == null || value.isEmpty){
                          return 'Required !';
                        }
                        return null;
                      },
                      decoration:const InputDecoration(
                        labelText:'User name',
                        hintText:'Example:- John doe',
                        prefixIcon:Icon(
                          Icons.person_rounded
                        ),
                        border:OutlineInputBorder(
                          borderRadius:BorderRadius.all(
                            Radius.circular(20)
                          )
                        )
                      )
                    ),
                  ),

                  //Email
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical:10),
                    child: TextFormField(
                      controller:_emailController,
                      validator:(value){
                        if(value == null || value.isEmpty){
                          return 'Required !';
                        }
                        return null;
                      },
                      decoration:const InputDecoration(
                        labelText:'Email',
                        hintText:'Example:- Johndoe@gmail.com',
                        prefixIcon:Icon(
                          Icons.email_rounded
                        ),
                        border:OutlineInputBorder(
                          borderRadius:BorderRadius.all(
                            Radius.circular(20)
                          )
                        )
                      )
                    ),
                  ),

                  //Password
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical:10),
                    child: TextFormField(
                      obscureText:visibility,
                      controller:_passController,
                      validator:(value){
                        if(value == null || value.isEmpty){
                          return 'Required !';
                        }
                        return null;
                      },
                      decoration:InputDecoration(
                        labelText:'Password',
                        hintText:'Enter your password',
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
                            visibility ? Icons.visibility_off_rounded : Icons.visibility_rounded
                          )
                        ),
                        border:const OutlineInputBorder(
                          borderRadius:BorderRadius.all(
                            Radius.circular(20)
                          )
                        )
                      )
                    ),
                  ),

                  //ConfirmPassword
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical:10),
                    child: TextFormField(
                      obscureText:visibility,
                      controller:_confController,
                      validator:(value){
                        if(value == null || value.isEmpty){
                          return 'Required !';
                        }else if(value != _passController.text){
                          return 'Passwords didn\'t match correctly !';
                        }
                        return null;
                      },
                      decoration:InputDecoration(
                        labelText:'Confirm password',
                        hintText:'Re-enter password',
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
                            visibility ? Icons.visibility_off_rounded : Icons.visibility_rounded
                          )
                        ),
                        border:const OutlineInputBorder(
                          borderRadius:BorderRadius.all(
                            Radius.circular(20)
                          )
                        )
                      )
                    ),
                  ),

                  SizedBox(
                    height:MediaQuery.of(context).size.height * 0.04
                  ),

                  //SignUp
                  ElevatedButton(
                    onPressed:(){
                      if(_formKey.currentState!.validate()){
                        signUp();
                      }
                    },
                    child:const Text('Signup')
                  ),

                  SizedBox(
                    height:MediaQuery.of(context).size.height * 0.015
                  ),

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

                  //Already Have An Account?
                  Row(
                    mainAxisAlignment:MainAxisAlignment.center,
                    children:[
                      const Text('Already have an account?'),
                      TextButton(
                        onPressed:(){
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder:(context)=>const loginApp()
                            ),
                              (route)=>false
                          );
                        },
                        child:const Text('Login')
                      )
                    ]
                  )


                ]
              ),
            )
          ),
        )
      )
    );
  }
}
